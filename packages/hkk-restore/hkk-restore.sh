set -Eeuo pipefail
shopt -s inherit_errexit nullglob
umask 077
export LC_ALL=C

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
valid_id() { [[ $1 =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]]; }

usage() {
  cat <<'HELP'
hkk-restore restore --online TRANSACTION pre|post root|home|both
hkk-restore single --online root|home NUMBER
hkk-restore resume --online
hkk-restore list --online

hkk-restore restore TOP TRANSACTION pre|post root|home|both|combined [EFI]
hkk-restore single TOP root|home NUMBER
hkk-restore resume TOP
hkk-restore list TOP
hkk-restore purge TOP RESTORE-ID --yes

Online restores activate after reboot and keep the original subvolumes.
TOP: sole offline mount of the filesystem, subvolid=5.
EFI: by-partuuid path, required for combined restore only.
HELP
}

if [[ ${1:-} == --help || ${1:-} == help ]]; then
  usage
  exit 0
fi

[[ $EUID -eq 0 ]] || fail 'Run as root'
[[ $# -ge 2 ]] || { usage; exit 1; }

cmd=$1
online=false

if [[ $2 == --online ]]; then
  case $cmd in
    restore|single|resume|list) ;;
    *) fail 'Unsupported online action';;
  esac

  if [[ ${HKK_RESTORE_PRIVATE:-} != 1 ]]; then
    exec unshare --mount --propagation private -- env HKK_RESTORE_PRIVATE=1 "$0" "$@"
  fi

  online=true
  device=$(findmnt -rn -v -M / -t btrfs -o SOURCE) && [[ -b $device ]] || fail 'Cannot identify the mounted Btrfs root device'
  [[ $(findmnt -rn -M /nix -t btrfs -o FSROOT) == /@nix && $(findmnt -rn -v -M /nix -t btrfs -o SOURCE) == "$device" ]] || fail 'Expected /nix mounted from @nix on the root filesystem'

  top=$(mktemp -d /run/hkk-restore.XXXXXX)
  trap 'if mountpoint -q "$top"; then umount "$top"; fi; rmdir -- "$top"' EXIT
  mount -t btrfs -o subvolid=5 "$device" "$top"
else
  top=$(realpath -e -- "$2")
  [[ $top == /mnt/* ]] || fail 'Expected a separate mount under /mnt'

  uuid=$(findmnt -rn -M "$top" -o UUID)

  [[ -n $uuid ]] || fail 'Cannot identify filesystem UUID'
  [[ $(findmnt -rn -t btrfs -o UUID | grep -Fxc "$uuid") == 1 ]] || fail 'Other mounts of target filesystem exist'
fi
shift 2

[[ $(findmnt -rn -M "$top" -o FSTYPE) == btrfs && $(findmnt -rn -M "$top" -o FSROOT) == / ]] || fail 'Mount Btrfs top-level first'
[[ $(findmnt -rn -M "$top" -o OPTIONS) == rw,* ]] || fail 'Top-level must be writable'
[[ $(findmnt -rn -R "$top" -o TARGET) == "$top" ]] || fail 'Nested mounts exist'
[[ $(btrfs inspect-internal rootid "$top") == 5 ]] || fail 'Not subvolid=5'

cd /

state=$top/@nix/var/hkk-snapshots
journal=$state/.restore.json
archive=$state/.restores
gc=$top/@nix/var/nix/gcroots/hkk-restores

[[ -d $state ]] || fail 'Transaction registry not found'
[[ ! -e $state/.gc.json ]] || fail 'GC maintenance unfinished'

install -d -m 0700 -- "$archive"

exec 9>>"$state/transaction.lock"
flock -n 9 || fail 'Registry locked'

save() {
  local tmp
  tmp=$(mktemp "$state/.restore.XXXXXX") || return 1

  if ! jq "$@" > "$tmp" || ! sync -f "$tmp" || ! mv -T -- "$tmp" "$journal"; then
    rm -f -- "$tmp"
    return 1
  fi

  sync -f "$state"
}

update() {
  local filter=$1
  shift
  save "$@" "($filter)|.updated_at=(now|todateiso8601)" "$journal"
}

subid() {
  btrfs subvolume show "$1" >/dev/null && btrfs inspect-internal rootid "$1"
}

original_id() {
  local c=$1 path=/

  if [[ $online == true ]]; then
    [[ $c == root ]] || path=/home
    [[ $(findmnt -rn -M "$path" -t btrfs -o FSROOT) == "/@$c" &&
       $(findmnt -rn -v -M "$path" -t btrfs -o SOURCE) == "$device" ]] || fail "Expected @$c mounted at $path. Reboot after a previous restore before starting another."
  fi

  subid "$top/@$c"
}

validate_source() {
  local c=$1 n=$2 id=$3 phase=$4 system=$5 dir xml

  [[ $n =~ ^[1-9][0-9]*$ ]] || fail 'Invalid snapshot number'

  if [[ $c == root ]]; then
    dir=$top/@snapshots/$n
  else
    dir=$top/@home_snapshots/$n
  fi

  xml=$dir/info.xml

  [[ -f $xml && -d $dir/snapshot ]] || fail 'Snapshot files missing'
  [[ $(xmlstarlet sel -t -v '/snapshot/num' "$xml") == "$n" ]] || fail 'Snapshot number mismatch'
  [[ $(xmlstarlet sel -t -v '/snapshot/type' "$xml") == "$phase" ]] || fail 'Snapshot phase mismatch'

  if [[ $phase != single ]]; then
    [[ $(xmlstarlet sel -t -v '/snapshot/userdata[key="transaction_id"]/value' "$xml") == "$id" ]] || fail 'Snapshot transaction mismatch'
    [[ $(xmlstarlet sel -t -v '/snapshot/userdata[key="system"]/value' "$xml") == "$system" ]] || fail 'Snapshot system mismatch'
  fi

  [[ $(btrfs property get -ts "$dir/snapshot" ro) == ro=true ]] || fail 'Source is not read-only'

  printf '%s\n' "$dir/snapshot"
}

validate_closure() {
  [[ $1 =~ ^/nix/store/[0-9a-z]{32}-[^/]+$ && -x $top/@nix/store/${1##*/}/bin/switch-to-configuration ]] || fail 'Selected closure is missing'
}

mount_install() {
  local system=$1 efi=$2 m dev

  validate_closure "$system"

  [[ $efi == /dev/disk/by-partuuid/* && -b $efi && $(blkid -s TYPE -o value "$efi") == vfat ]] || fail 'Invalid EFI partition'
  [[ -z $(findmnt -rn -S "$(readlink -e "$efi")") ]] || fail 'EFI is already mounted'

  m=$(mktemp -d /mnt/hkk-restore.XXXXXX)
  dev=$(findmnt -rn -M "$top" -o SOURCE)

  (
    trap 'umount -R "$m"; rmdir "$m"' EXIT

    mount -o subvol=@root "$dev" "$m"
    mount -o subvol=@nix "$dev" "$m/nix"
    mount -o subvol=@home "$dev" "$m/home"
    mount -o subvol=@var_log "$dev" "$m/var/log"
    mount -o subvol=@snapshots "$dev" "$m/.snapshots"
    mount -o subvol=@home_snapshots "$dev" "$m/home/.snapshots"
    mount -o umask=0077 "$efi" "$m/boot"

    nixos-install --root "$m" --system "$system" --no-root-passwd --no-channel-copy

    [[ $(readlink "$m/nix/var/nix/profiles/system") =~ system-[0-9]+-link$ ]] || fail 'Invalid profile after install'

    [[ $(readlink "$m/nix/var/nix/profiles/$(basename "$(readlink "$m/nix/var/nix/profiles/system")")") == "$system" ]] || fail 'Profile not set to requested closure'

    sync
  )
}

resume() {
  local rid source_id phase system mode efi c n src dst old new oldid newid previous online_restore

  [[ -f $journal ]] || fail 'No pending restore'

  online_restore=$(jq -er 'if .online == true then "true" else "false" end' "$journal")
  [[ $online != true || $online_restore == true ]] || fail 'Pending restore requires an offline mount'

  rid=$(jq -er '.restore_id' "$journal")
  valid_id "$rid" || fail 'Invalid restore ID'

  source_id=$(jq -r '.source_transaction' "$journal")
  phase=$(jq -er '.phase' "$journal")

  case $phase in
    pre|post) valid_id "$source_id" || fail 'Invalid source transaction ID';;
    single) [[ -z $source_id ]] || fail 'Invalid single restore';;
    *) fail 'Invalid phase';;
  esac

  system=$(jq -er '.system' "$journal")
  mode=$(jq -er '.mode' "$journal")
  efi=$(jq -r '.efi' "$journal")

  case $mode in
    root|home|both|combined) ;;
    *) fail 'Invalid mode';;
  esac

  previous=$(jq -er '.previous_profile' "$journal")

  validate_closure "$previous"

  install -d -m 0700 -- "$gc"

  if [[ ! -L $gc/$rid ]]; then
    ln -s -- "$previous" "$gc/$rid"
  fi

  [[ $(readlink "$gc/$rid") == "$previous" ]] || fail 'Archive GC root mismatch'

  sync -f "$gc"

  for c in root home; do
    n=$(jq -r --arg c "$c" '.volumes[$c].snapshot // 0' "$journal")

    [[ $n != 0 ]] || continue

    dst=$top/@$c
    old=$top/@hkk-old-$rid-$c
    new=$top/@hkk-new-$rid-$c

    oldid=$(jq -er --arg c "$c" '.volumes[$c].original_id' "$journal")
    newid=$(jq -r --arg c "$c" '.volumes[$c].new_id // 0' "$journal")

    if [[ $newid == 0 ]]; then
      [[ -d $dst && $(subid "$dst") == "$oldid" && ! -e $old ]] || fail 'Unexpected original subvolume state'

      if [[ ! -e $new ]]; then
        src=$(validate_source "$c" "$n" "$source_id" "$phase" "$system")
        btrfs subvolume snapshot "$src" "$new"
      fi

      [[ $(btrfs property get -ts "$new" ro) == ro=false ]] || fail 'New subvolume is not writable'

      newid=$(subid "$new")

      sync -f "$top"

      update '.volumes[$c].new_id=$n' --arg c "$c" --arg n "$newid"
    fi
  done

  for c in root home; do
    oldid=$(jq -r --arg c "$c" '.volumes[$c].original_id // empty' "$journal")
    [[ -n $oldid ]] || continue

    dst=$top/@$c
    old=$top/@hkk-old-$rid-$c
    new=$top/@hkk-new-$rid-$c
    newid=$(jq -er --arg c "$c" '.volumes[$c].new_id' "$journal")

    if [[ $online_restore == true ]]; then
      if [[ ! -e $old ]]; then
        # After an interrupted exchange, the original is already at $new.
        if [[ $(subid "$dst") == "$oldid" ]]; then
          [[ $(subid "$new") == "$newid" ]] || fail 'Unexpected state before exchange'
          mv --exchange --no-copy -T -- "$dst" "$new"
          sync -f "$top"
        fi

        [[ $(subid "$dst") == "$newid" && $(subid "$new") == "$oldid" ]] || fail 'Unexpected state after exchange'
        mv --no-copy -T -- "$new" "$old"
        sync -f "$top"
      fi
    else
      if [[ ! -e $old ]]; then
        [[ $(subid "$dst") == "$oldid" && $(subid "$new") == "$newid" ]] || fail 'Unexpected state before rename'
        mv -T -- "$dst" "$old"
        sync -f "$top"
      fi

      [[ $(subid "$old") == "$oldid" ]] || fail 'Archived subvolume mismatch'

      if [[ ! -e $dst ]]; then
        [[ $(subid "$new") == "$newid" ]] || fail 'New subvolume missing'
        mv -T -- "$new" "$dst"
        sync -f "$top"
      fi
    fi

    [[ $(subid "$dst") == "$newid" && $(subid "$old") == "$oldid" && ! -e $new ]] || fail 'Restored subvolume mismatch'

    update '.volumes[$c].done=true' --arg c "$c"
  done

  if [[ $mode == combined ]]; then
    update '.status="installing"'
    mount_install "$system" "$efi"
  fi

  update '.status="complete"'

  mv -T -- "$journal" "$archive/$rid.json"
  sync -f "$state"

  printf 'Restore complete: %s\nOriginal subvolumes preserved as @hkk-old-%s-*\n' "$rid" "$rid"
  if [[ $online == true ]]; then
    printf 'The restored subvolumes are selected for the next boot.\n'
  fi
}

previous_profile() {
  local profile link previous

  profile=$top/@nix/var/nix/profiles/system
  link=$(readlink "$profile")

  [[ ${link##*/} =~ ^system-[0-9]+-link$ ]] || fail 'Invalid previous profile'

  previous=$(readlink "${profile%/*}/${link##*/}")

  validate_closure "$previous"

  printf '%s\n' "$previous"
}

case $cmd in
  restore)
    [[ $# == 3 || $# == 4 ]] || { usage; exit 1; }
    [[ ! -e $journal ]] || fail 'Previous restore pending: use resume'

    id=$1
    phase=$2
    mode=$3
    efi=${4:-}

    valid_id "$id" || fail 'Invalid transaction ID'

    case $phase in
      pre) side=before;;
      post) side=after;;
      *) fail 'Invalid phase';;
    esac

    case $mode in
      root|home|both|combined) ;;
      *) fail 'Invalid mode';;
    esac

    if [[ $mode == combined ]]; then
      [[ $online == false ]] || fail 'Combined restore requires an offline mount'
      [[ -n $efi ]] || fail 'EFI required'
    else
      [[ -z $efi ]] || fail 'Unexpected EFI argument'
    fi

    record=$state/$id/transaction.json

    jq -e --arg id "$id" '.transaction_id==$id and (.status=="complete" or .status=="recovered" or .status=="failed" or .status=="abandoned" or .status=="awaiting-boot")' "$record" >/dev/null || fail 'Source transaction not available'

    system=$(jq -er --arg side "$side" '.[$side].active_system' "$record")

    if [[ $mode == combined ]]; then
      validate_closure "$system"

      [[ $efi == /dev/disk/by-partuuid/* && -b $efi && $(blkid -s TYPE -o value "$efi") == vfat ]] || fail 'Invalid EFI partition'
    fi

    volumes='{}'

    for c in root home; do
      [[ $mode == "$c" || $mode == both || $mode == combined ]] || continue

      n=$(jq -er --arg p "$phase" --arg c "$c" '.[$p][$c]' "$record")

      validate_source "$c" "$n" "$id" "$phase" "$system" >/dev/null

      oldid=$(original_id "$c")

      volumes=$(jq -c --arg c "$c" --arg n "$n" --arg old "$oldid" '.[$c]={snapshot:$n,original_id:$old,new_id:null,done:false}' <<< "$volumes")
    done

    previous=$(previous_profile)
    rid=$(uuidgen)

    save -n --arg rid "$rid" --arg id "$id" --arg previous "$previous" --arg phase "$phase" --arg mode "$mode" --arg system "$system" --arg efi "$efi" --argjson volumes "$volumes" --argjson online "$online" '{restore_id:$rid,source_transaction:$id,phase:$phase,mode:$mode,system:$system,previous_profile:$previous,efi:$efi,status:"restoring",created_at:(now|todateiso8601),volumes:$volumes,online:$online}'

    resume;;

  single)
    [[ $# == 2 && ( $1 == root || $1 == home ) ]] || fail 'Usage: single TOP root|home NUMBER'
    [[ ! -e $journal ]] || fail 'Previous restore pending'

    mode=$1
    n=$2

    previous=$(previous_profile)

    validate_source "$mode" "$n" '' single "$previous" >/dev/null

    oldid=$(original_id "$mode")
    rid=$(uuidgen)

    volumes=$(jq -cn --arg c "$mode" --arg n "$n" --arg old "$oldid" '{($c):{snapshot:$n,original_id:$old,new_id:null,done:false}}')

    save -n --arg rid "$rid" --arg mode "$mode" --arg previous "$previous" --argjson volumes "$volumes" --argjson online "$online" '{restore_id:$rid,source_transaction:"",phase:"single",mode:$mode,system:$previous,previous_profile:$previous,efi:"",status:"restoring",created_at:(now|todateiso8601),volumes:$volumes,online:$online}'

    resume;;

  resume)
    [[ $# == 0 ]] || fail 'Unexpected arguments'
    resume;;

  list)
    [[ $# == 0 ]] || fail 'Unexpected arguments'

    for file in "$archive"/*.json "$journal"; do
      if [[ -f $file ]]; then
        jq . "$file"
      fi
    done;;

  purge)
    [[ $# == 2 && $2 == --yes ]] || fail 'Usage: purge TOP RESTORE-ID --yes'
    [[ ! -e $journal ]] || fail 'Pending restore'

    rid=$1

    valid_id "$rid" || fail 'Invalid restore ID'

    file=$archive/$rid.json

    jq -e --arg id "$rid" '.restore_id==$id and .status=="complete"' "$file" >/dev/null || fail 'Unknown restore'

    for c in root home; do
      oldid=$(jq -r --arg c "$c" '.volumes[$c].original_id//empty' "$file")
      [[ -n $oldid ]] || continue

      old=$top/@hkk-old-$rid-$c
      [[ -e $old ]] || continue

      [[ $(subid "$old") == "$oldid" ]] || fail 'Archive identity mismatch'

      btrfs subvolume delete "$old"
    done

    sync -f "$top"

    rm -f -- "$gc/$rid"
    sync -f "$top"

    printf 'Original subvolumes removed for %s\n' "$rid";;

  *)
    usage
    fail 'Unknown action';;
esac
