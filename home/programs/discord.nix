{ pkgs, lib, ... }:

{
  programs.vesktop = {
    mutableSettings = lib.mkDefault true;
    vencord.mutableSettings = lib.mkDefault true;

    settings = {
      appBadge             = lib.mkDefault false;
      arRPC                = lib.mkDefault false;
      checkUpdates         = lib.mkDefault false;
      customTitleBar       = lib.mkDefault true;
      nativeTitleBar       = lib.mkDefault true;
      disableMinSize       = lib.mkDefault true;
      minimizeToTray       = lib.mkDefault true;
      tray                 = lib.mkDefault true;
      splashBackground     = lib.mkDefault "#000000";
      splashColor          = lib.mkDefault "#ffffff";
      splashTheming        = lib.mkDefault true;
      staticTitle          = lib.mkDefault true;
      hardwareAcceleration = lib.mkDefault true;
      discordBranch        = lib.mkDefault "stable";
    };

    vencord.settings = {
      autoUpdate 	     = lib.mkDefault false;
      autoUpdateNotification = lib.mkDefault false;
      disableMinSize 	     = lib.mkDefault true;
      notifyAboutUpdates     = lib.mkDefault false;
      useQuickCss            = lib.mkDefault true;

      # Plugins names and options are defined in ~/.config/vesktop/settings/settings.json 
      plugins = {
        ChatInputButtonAPI.enabled      = lib.mkDefault true;
	CommandsAPI.enabled             = lib.mkDefault true;
	MemberListDecoratorsAPI.enabled = lib.mkDefault true;
	MessageAccessoriesAPI.enabled   = lib.mkDefault true;
	MessageDecorationsAPI.enabled   = lib.mkDefault true;
	MessageEventsAPI.enabled        = lib.mkDefault true;
	MessagePopoverAPI.enabled       = lib.mkDefault true;
	MessageUpdaterAPI.enabled       = lib.mkDefault true;
	UserSettingsAPI.enabled         = lib.mkDefault true;
	AlwaysTrust.enabled		= lib.mkDefault true;
	BetterUploadButton.enabled      = lib.mkDefault true;
        BiggerStreamPreview.enabled     = lib.mkDefault true;
	ClearURLs.enabled               = lib.mkDefault true;
	CrashHandler.enabled            = lib.mkDefault true;
	ImageZoom.enabled               = lib.mkDefault true;
	SortFriendRequests.enabled      = lib.mkDefault true;
 	VoiceChatDoubleClick.enabled    = lib.mkDefault true;
	WebScreenShareFixes.enabled     = lib.mkDefault true;	
	YoutubeAdblock.enabled          = lib.mkDefault true;
	SupportHelper.enabled           = lib.mkDefault true;
        BadgeAPI.enabled                = lib.mkDefault true;
	DisableDeepLinks.enabled        = lib.mkDefault true;
	AddAttachments.enabled          = lib.mkDefault true;
	BetterYouTubeEmbeds.enabled     = lib.mkDefault true;
	BetterSearch.enabled		= lib.mkDefault true;
	DirectFileDownload.enabled      = lib.mkDefault true;
	ContextMenuAPI.enabled          = lib.mkDefault true;
	FixDiscordCss.enabled           = lib.mkDefault true;
	NoticesAPI.enabled              = lib.mkDefault true;
	VesktopPatches.enabled          = lib.mkDefault true;
	ConcatenatedComponentExtractor.enabled = lib.mkDefault true;

	AnonymiseFileNames = {
	  enabled 	     = lib.mkDefault true;
          anonymiseByDefault = lib.mkDefault false;
	};

	BetterSettings = {
	  enabled        = lib.mkDefault true;
          disableFade    = lib.mkDefault true;
	  eagerLoad 	 = lib.mkDefault true;
          organizerMernu = lib.mkDefault true;
	};

	Dearrow = {
	  enabled          = lib.mkDefault true;
          hideButton       = lib.mkDefault false;
          replaceElements  = lib.mkDefault 0;
          dearrowByDefault = lib.mkDefault true;
	};

	FakeNitro = {
	  enabled                   = lib.mkDefault true;
          enableStickerBypass       = lib.mkDefault true;
          enableStreamQualityBypass = lib.mkDefault true;
          enableEmojiBypass         = lib.mkDefault true;
          transformEmojis           = lib.mkDefault true;
          transformStickers         = lib.mkDefault true;
	};

        MemberCountr = {
	  enabled       = lib.mkDefault true;
          memberList    = lib.mkDefault true;
          toolTip       = lib.mkDefault true;
          voiceActivity = lib.mkDefault true;
        };

        MessageLogger = {
          enabled               = lib.mkDefault true;
          ignoreChannels        = lib.mkDefault "";
          ignoreGuilds          = lib.mkDefault "";
          logEdits              = lib.mkDefault true;
          logDeletes            = lib.mkDefault true;
          inlineEdits           = lib.mkDefault true;
          logDeletedAttachments = lib.mkDefault true;
        };

	RoleColorEverywhere = {
	  enabled      = lib.mkDefault true;
	  chatMentions = lib.mkDefault true;
          memberList   = lib.mkDefault true;
          voiceUsers   = lib.mkDefault true;
          reactorList  = lib.mkDefault true;
          pollResults  = lib.mkDefault true;
	};

	SilentTyping = {
	  enabled      = lib.mkDefault true;
          isEnabled    = lib.mkDefault true;
          showIcon     = lib.mkDefault true;
          showTypingIn = lib.mkDefault "";
          contextMenu  = lib.mkDefault true;
	};

        TypingIndicator = {
          enabled               = lib.mkDefault true;
          includeMutedChannels  = lib.mkDefault false;
          includeCurrentChannel = lib.mkDefault true;
        };

	TypingTweaks = {
	  enabled               = lib.mkDefault true;
          alternativeFormatting = lib.mkDefault true;
          showRoleColors        = lib.mkDefault true;
          showAvatars           = lib.mkDefault true;
	};

        UserVoiceShow = {
	  enabled                = lib.mkDefault true;
          showInUserProfileModal = lib.mkDefault true;
          showInMemberList       = lib.mkDefault true;
          showInMessages         = lib.mkDefault true;
	};
	
	WebKeybinds = {
	  enabled                = lib.mkDefault true;
          showNavigationButtons  = lib.mkDefault true;
          overrideCommonKeybinds = lib.mkDefault true;
	};

        WhoReacted = {
	  enabled          = lib.mkDefault true;
          clickableAvatars = lib.mkDefault true; 
	};

	NoTrack = {
	  enabled            = lib.mkDefault true;
	  disableAnalytics   = lib.mkDefault true;
          allowBadgeTracking = lib.mkDefault true;
	};

	WebContextMenus = {
	  enabled = lib.mkDefault true;
          addBack = lib.mkDefault true;
	};

        Settings = {
	  enabled                       = lib.mkDefault true;
          settingsLocation              = lib.mkDefault "aboveNitro";
	  includeVencordInfoWhenCopying = lib.mkDefault true;
	};

	CharacterCounter = {
	  enabled      = lib.mkDefault true;
          colorEffects = lib.mkDefault true;
	};
      };
    };
  };
}
