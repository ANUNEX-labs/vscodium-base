#!/usr/bin/env bash
# shellcheck disable=SC1091,2154

set -e

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  cp -rp src/insider/* vscode/
else
  cp -rp src/stable/* vscode/
fi

cp -f LICENSE vscode/LICENSE.txt
# The installer's license page shows only QAL's own terms (like Cursor does). The MIT license text stays inside the app (LICENSE.txt and
# ThirdPartyNotices.txt in the installation folder): the MIT license requires that notice to ship with the software, not to be shown on the installer page.
cp -f qal-installer-license.txt vscode/LICENSE.installer.txt

cd vscode || { echo "'vscode' dir not found"; exit 1; }

{ set +x; } 2>/dev/null

# {{{ product.json
cp product.json{,.bak}

setpath() {
  local jsonTmp
  { set +x; } 2>/dev/null
  jsonTmp=$( jq --arg 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath_json() {
  local jsonTmp
  { set +x; } 2>/dev/null
  jsonTmp=$( jq --argjson 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath "product" "checksumFailMoreInfoUrl" "https://go.microsoft.com/fwlink/?LinkId=828886"
setpath "product" "documentationUrl" "https://go.microsoft.com/fwlink/?LinkID=533484#vscode"
setpath_json "product" "extensionsGallery" '{"serviceUrl": "https://open-vsx.org/vscode/gallery", "itemUrl": "https://open-vsx.org/vscode/item", "latestUrlTemplate": "https://open-vsx.org/vscode/gallery/{publisher}/{name}/latest", "controlUrl": "https://raw.githubusercontent.com/EclipseFdn/publish-extensions/refs/heads/master/extension-control/extensions.json"}'

setpath "product" "introductoryVideosUrl" "https://go.microsoft.com/fwlink/?linkid=832146"
setpath "product" "keyboardShortcutsUrlLinux" "https://go.microsoft.com/fwlink/?linkid=832144"
setpath "product" "keyboardShortcutsUrlMac" "https://go.microsoft.com/fwlink/?linkid=832143"
setpath "product" "keyboardShortcutsUrlWin" "https://go.microsoft.com/fwlink/?linkid=832145"
setpath "product" "licenseUrl" "https://github.com/VSCodium/vscodium/blob/master/LICENSE"
setpath_json "product" "linkProtectionTrustedDomains" '["https://open-vsx.org"]'
setpath "product" "releaseNotesUrl" "https://go.microsoft.com/fwlink/?LinkID=533483#vscode"
setpath "product" "reportIssueUrl" "https://github.com/VSCodium/vscodium/issues/new"
setpath "product" "requestFeatureUrl" "https://go.microsoft.com/fwlink/?LinkID=533482"
setpath "product" "tipsAndTricksUrl" "https://go.microsoft.com/fwlink/?linkid=852118"
setpath "product" "twitterUrl" "https://go.microsoft.com/fwlink/?LinkID=533687"

if [[ "${DISABLE_UPDATE}" != "yes" ]]; then
  setpath "product" "updateUrl" "https://raw.githubusercontent.com/VSCodium/versions/refs/heads/master"

  if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
    setpath "product" "downloadUrl" "https://github.com/VSCodium/vscodium-insiders/releases"
  else
    setpath "product" "downloadUrl" "https://github.com/VSCodium/vscodium/releases"
  fi

  # if [[ "${OS_NAME}" == "windows" ]]; then
  #   setpath_json "product" "win32VersionedUpdate" "true"
  # fi
fi

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "product" "nameShort" "VSCodium - Insiders"
  setpath "product" "nameLong" "VSCodium - Insiders"
  setpath "product" "applicationName" "codium-insiders"
  setpath "product" "dataFolderName" ".vscodium-insiders"
  setpath "product" "linuxIconName" "vscodium-insiders"
  setpath "product" "quality" "insider"
  setpath "product" "urlProtocol" "vscodium-insiders"
  setpath "product" "serverApplicationName" "codium-server-insiders"
  setpath "product" "serverDataFolderName" ".vscodium-server-insiders"
  setpath "product" "darwinBundleIdentifier" "com.vscodium.VSCodiumInsiders"
  setpath "product" "win32AppUserModelId" "VSCodium.VSCodiumInsiders"
  setpath "product" "win32DirName" "VSCodium Insiders"
  setpath "product" "win32MutexName" "vscodiuminsiders"
  setpath "product" "win32NameVersion" "VSCodium Insiders"
  setpath "product" "win32RegValueName" "VSCodiumInsiders"
  setpath "product" "win32ShellNameShort" "VSCodium Insiders"
  setpath "product" "win32AppId" "{{EF35BB36-FA7E-4BB9-B7DA-D1E09F2DA9C9}"
  setpath "product" "win32x64AppId" "{{B2E0DDB2-120E-4D34-9F7E-8C688FF839A2}"
  setpath "product" "win32arm64AppId" "{{44721278-64C6-4513-BC45-D48E07830599}"
  setpath "product" "win32UserAppId" "{{ED2E5618-3E7E-4888-BF3C-A6CCC84F586F}"
  setpath "product" "win32x64UserAppId" "{{20F79D0D-A9AC-4220-9A81-CE675FFB6B41}"
  setpath "product" "win32arm64UserAppId" "{{2E362F92-14EA-455A-9ABD-3E656BBBFE71}"
  setpath "product" "tunnelApplicationName" "codium-insiders-tunnel"
  setpath "product" "win32TunnelServiceMutex" "vscodiuminsiders-tunnelservice"
  setpath "product" "win32TunnelMutex" "vscodiuminsiders-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "90AAD229-85FD-43A3-B82D-8598A88829CF"
  setpath "product" "win32ContextMenu.arm64.clsid" "7544C31C-BDBF-4DDF-B15E-F73A46D6723D"
else
  setpath "product" "nameShort" "VSCodium"
  setpath "product" "nameLong" "VSCodium"
  setpath "product" "applicationName" "codium"
  setpath "product" "linuxIconName" "vscodium"
  setpath "product" "quality" "stable"
  setpath "product" "urlProtocol" "vscodium"
  setpath "product" "serverApplicationName" "codium-server"
  setpath "product" "serverDataFolderName" ".vscodium-server"
  setpath "product" "darwinBundleIdentifier" "com.vscodium"
  setpath "product" "win32AppUserModelId" "VSCodium.VSCodium"
  setpath "product" "win32DirName" "VSCodium"
  setpath "product" "win32MutexName" "vscodium"
  setpath "product" "win32NameVersion" "VSCodium"
  setpath "product" "win32RegValueName" "VSCodium"
  setpath "product" "win32ShellNameShort" "VSCodium"
  setpath "product" "win32AppId" "{{763CBF88-25C6-4B10-952F-326AE657F16B}"
  setpath "product" "win32x64AppId" "{{88DA3577-054F-4CA1-8122-7D820494CFFB}"
  setpath "product" "win32arm64AppId" "{{67DEE444-3D04-4258-B92A-BC1F0FF2CAE4}"
  setpath "product" "win32UserAppId" "{{0FD05EB4-651E-4E78-A062-515204B47A3A}"
  setpath "product" "win32x64UserAppId" "{{2E1F05D1-C245-4562-81EE-28188DB6FD17}"
  setpath "product" "win32arm64UserAppId" "{{57FD70A5-1B8D-4875-9F40-C5553F094828}"
  setpath "product" "tunnelApplicationName" "codium-tunnel"
  setpath "product" "win32TunnelServiceMutex" "vscodium-tunnelservice"
  setpath "product" "win32TunnelMutex" "vscodium-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "D910D5E6-B277-4F4A-BDC5-759A34EEE25D"
  setpath "product" "win32ContextMenu.arm64.clsid" "4852FC55-4A84-4EA1-9C86-D53BE3DF83C0"
fi

setpath_json "product" "tunnelApplicationConfig" '{}'

jsonTmp=$( jq -s '.[0] * .[1]' product.json ../product.json )
echo "${jsonTmp}" > product.json && unset jsonTmp
jsonTmp=$( jq -s '.[0] * .[1]' product.json ../product.qal.json )
echo "${jsonTmp}" > product.json && unset jsonTmp

cat product.json
# }}}

# include common functions
. ../utils.sh

# {{{ apply patches

echo "APP_NAME=\"${APP_NAME}\""
echo "APP_NAME_LC=\"${APP_NAME_LC}\""
echo "ASSETS_REPOSITORY=\"${ASSETS_REPOSITORY}\""
echo "BINARY_NAME=\"${BINARY_NAME}\""
echo "GH_REPO_PATH=\"${GH_REPO_PATH}\""
echo "GLOBAL_DIRNAME=\"${GLOBAL_DIRNAME}\""
echo "ORG_NAME=\"${ORG_NAME}\""
echo "TUNNEL_APP_NAME=\"${TUNNEL_APP_NAME}\""

if [[ "${DISABLE_UPDATE}" == "yes" ]]; then
  apply_patch ../patches/00-update-disable.patch.yet
fi

for file in ../patches/*.json; do
  if [[ -f "${file}" ]]; then
    apply_actions "${file}"
  fi
done

for file in ../patches/*.patch; do
  if [[ -f "${file}" ]]; then
    apply_patch "${file}"
  fi
done

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  for file in ../patches/insider/*.patch; do
    if [[ -f "${file}" ]]; then
      apply_patch "${file}"
    fi
  done
fi

if [[ -d "../patches/${OS_NAME}/" ]]; then
  for file in "../patches/${OS_NAME}/"*.patch; do
    if [[ -f "${file}" ]]; then
      apply_patch "${file}"
    fi
  done
fi

for file in ../patches/user/*.patch; do
  if [[ -f "${file}" ]]; then
    apply_patch "${file}"
  fi
done
# }}}

set -x

# {{{ install dependencies
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

if [[ "${OS_NAME}" == "linux" ]]; then
  export VSCODE_SKIP_NODE_VERSION_CHECK=1

  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
elif [[ "${OS_NAME}" == "windows" ]]; then
  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
else
  if [[ "${CI_BUILD}" != "no" ]]; then
    clang++ --version
  fi
fi

node build/npm/preinstall.ts

for i in {1..5}; do # try 5 times
  if [[ "${CI_BUILD}" != "no" && "${OS_NAME}" == "osx" ]]; then
    CXX=clang++ npm ci && break
  else
    npm ci && break
  fi

  if [[ $i == 5 ]]; then
    echo "Npm install failed too many times" >&2
    exit 1
  fi
  echo "Npm install failed $i, trying again..."

  sleep $(( 15 * (i + 1)))
done
# }}}

# package.json
cp package.json{,.bak}

setpath "package" "version" "${RELEASE_VERSION%-insider}"

replace 's|Microsoft Corporation|ANUNEX|' package.json
replace "s|--max-old-space-size=8192|--max-old-space-size=${MAX_OLD_SPACE_SIZE}|" package.json

cp resources/server/manifest.json{,.bak}

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "resources/server/manifest" "name" "VSCodium - Insiders"
  setpath "resources/server/manifest" "short_name" "VSCodium - Insiders"
else
  setpath "resources/server/manifest" "name" "VSCodium"
  setpath "resources/server/manifest" "short_name" "VSCodium"
fi

# announcements
replace "s|\\[\\/\\* BUILTIN_ANNOUNCEMENTS \\*\\/\\]|$( tr -d '\n' < ../announcements-builtin.json )|" src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.ts

../undo_telemetry.sh
sed -i 's|Editing evolved|Quantum, abstracted.|' src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.ts || true

# QAL Studio: the stock Welcome page is replaced by the welcome page of the built-in QAL extension.
# 1) Help > Welcome (and the Welcome command) opens the QAL welcome page.
replace 's#const activeEditor = editorService\.activeEditor;#const activeEditor = editorService.activeEditor;\n\t\tif (typeof walkthroughID !== "string") { if (!walkthroughID || !("category" in walkthroughID)) { void commandService.executeCommand("qal.showWelcome"); return; } }#' src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.contribution.ts
grep -q 'qal.showWelcome' src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.contribution.ts || { echo "QAL patch failed: Help > Welcome"; exit 1; }
# 2) The stock Welcome page never opens by itself at startup (the QAL extension decides when to show its own).
replace 's#if \(environmentService\.skipWelcome\) \{#if (environmentService.skipWelcome || true) {#' src/vs/workbench/contrib/welcomeGettingStarted/browser/startupPage.ts
grep -q 'skipWelcome || true' src/vs/workbench/contrib/welcomeGettingStarted/browser/startupPage.ts || { echo "QAL patch failed: startup welcome"; exit 1; }

# QAL Studio: Settings (gear menu, File > Preferences, Ctrl+,) opens the QAL settings page.
# Opening settings with a query (used by many internal links) and "Open Settings (UI)" still open the stock settings editor.
replace 's#// args takes a string for backcompat#// QAL Studio: plain Settings opens the QAL settings page\n\t\t\t\tif (!args) { return accessor.get(ICommandService).executeCommand("qal.openSettings"); }\n\t\t\t\t// args takes a string for backcompat#' src/vs/workbench/contrib/preferences/browser/preferences.contribution.ts
grep -q 'qal.openSettings' src/vs/workbench/contrib/preferences/browser/preferences.contribution.ts || { echo "QAL patch failed: Settings"; exit 1; }

# QAL Studio: Cursor-style title bar.
# 1) A compact project-name pill in the middle (click = quick open), so all the menus fit on the left.
replace 's#width: 38vw;#width: min(34vw, 240px);#' src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css
replace '/\.command-center-center \{$/,/^\}/ s#border-radius: [^;]*;#border-radius: 12px;#' src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css
grep -q 'min(34vw, 240px)' src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css || { echo "QAL patch failed: title bar pill"; exit 1; }
# 2) A "Toggle Primary Side Bar" button next to the back/forward arrows.
cat >> src/vs/workbench/browser/actions/layoutActions.ts <<'QAL_EOF'

// QAL Studio: Cursor-style "Toggle Primary Side Bar" button next to the back/forward arrows
MenuRegistry.appendMenuItem(MenuId.CommandCenter, {
	command: {
		id: ToggleSidebarVisibilityAction.ID,
		title: localize('qalToggleSideBar', "Toggle Primary Side Bar"),
		icon: panelLeftOffIcon,
		toggled: { condition: SideBarVisibleContext, icon: panelLeftIcon }
	},
	order: 0,
	when: ContextKeyExpr.has('config.workbench.navigationControl.enabled')
});
QAL_EOF
grep -q 'qalToggleSideBar' src/vs/workbench/browser/actions/layoutActions.ts || { echo "QAL patch failed: sidebar toggle button"; exit 1; }
# 2b) Full-window sign-up screen and onboarding (QAL Studio needs an account, like Cursor). While it is up, every part except the
#     editor is hidden: side bar, activity bar, panel, secondary side bar, status bar and the editor tabs. This does NOT use Zen Mode
#     (Zen Mode did not reliably hide the side bar at start-up). A guard hides any part that something tries to show during that time
#     (a key press, a view that opens itself). When the screen goes away, the side bar, status bar and activity bar come back, and the
#     panel and secondary side bar come back if they were open.
replace 's#(return this\.setPanelHidden\(hidden\);)#\1\n\t\t\tcase Parts.STATUSBAR_PART:\n\t\t\t\treturn this.setStatusBarHidden(hidden);#' src/vs/workbench/browser/layout.ts
grep -q 'case Parts.STATUSBAR_PART:' src/vs/workbench/browser/layout.ts || { echo "QAL patch failed: status bar in setPartHidden"; exit 1; }
replace "s#import \\{ DisposableStore \\} from '../../../base/common/lifecycle.js';#import { DisposableStore, IDisposable } from '../../../base/common/lifecycle.js';#" src/vs/workbench/browser/actions/layoutActions.ts
grep -q "DisposableStore, IDisposable" src/vs/workbench/browser/actions/layoutActions.ts || { echo "QAL patch failed: IDisposable import"; exit 1; }
cat >> src/vs/workbench/browser/actions/layoutActions.ts <<'QAL_EOF'

// QAL Studio: full-window account gate (sign-up screen and onboarding)
const QAL_GATE_PARTS: string[] = [Parts.SIDEBAR_PART, Parts.AUXILIARYBAR_PART, Parts.PANEL_PART, Parts.ACTIVITYBAR_PART, Parts.STATUSBAR_PART];
const qalGate: { active: boolean; tabs: IDisposable | undefined; guard: IDisposable | undefined; wasPanel: boolean; wasAux: boolean; wasActivity: boolean } = { active: false, tabs: undefined, guard: undefined, wasPanel: false, wasAux: false, wasActivity: false };
registerAction2(class QalAccountGateAction extends Action2 {
	constructor() {
		super({ id: 'qal.workbench.setGate', title: localize2('qalAccountGate', "QAL: Account Gate"), f1: false });
	}
	run(accessor: ServicesAccessor, on?: boolean): void {
		const layout = accessor.get(IWorkbenchLayoutService);
		const groups = accessor.get(IEditorGroupsService);
		const body = layout.mainContainer.ownerDocument.body;
		const hideAll = () => {
			for (const part of QAL_GATE_PARTS) {
				if (layout.isVisible(part as Parts)) { layout.setPartHidden(true, part as Parts); }
			}
		};
		if (on === true) {
			if (!qalGate.active) {
				qalGate.active = true;
				qalGate.wasPanel = layout.isVisible(Parts.PANEL_PART);
				qalGate.wasAux = layout.isVisible(Parts.AUXILIARYBAR_PART);
				// The activity bar part is only visible when its location is the left side. With the icons at the bottom/top it is hidden on purpose.
				qalGate.wasActivity = layout.isVisible(Parts.ACTIVITYBAR_PART);
				qalGate.tabs = groups.mainPart.enforcePartOptions({ showTabs: 'none' });
				qalGate.guard = layout.onDidChangePartVisibility(e => {
					if (qalGate.active && e.visible && QAL_GATE_PARTS.includes(e.partId)) { layout.setPartHidden(true, e.partId as Parts); }
				});
			}
			body.classList.add('qal-gate');
			hideAll();
		} else if (qalGate.active) {
			qalGate.active = false;
			qalGate.guard?.dispose(); qalGate.guard = undefined;
			qalGate.tabs?.dispose(); qalGate.tabs = undefined;
			body.classList.remove('qal-gate');
			// Bring back only what the gate hid. Showing the activity bar part when it is not on the left would leave an empty strip.
			if (qalGate.wasActivity) { layout.setPartHidden(false, Parts.ACTIVITYBAR_PART); }
			layout.setPartHidden(false, Parts.SIDEBAR_PART);
			layout.setPartHidden(false, Parts.STATUSBAR_PART);
			if (qalGate.wasPanel) { layout.setPartHidden(false, Parts.PANEL_PART); }
			if (qalGate.wasAux) { layout.setPartHidden(false, Parts.AUXILIARYBAR_PART); }
		}
	}
});
QAL_EOF
grep -q 'qal.workbench.setGate' src/vs/workbench/browser/actions/layoutActions.ts || { echo "QAL patch failed: account gate command"; exit 1; }
# 2d) While the sign-up screen is up (body.qal-gate) the title bar shows only the window buttons, like Cursor's first screen.
cat >> src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css <<'QAL_EOF'

/* QAL Studio: the sign-up screen hides the menu, the command center and the title bar actions */
body.qal-gate .monaco-workbench .part.titlebar .titlebar-left > *:not(.window-controls-container),
body.qal-gate .monaco-workbench .part.titlebar .titlebar-center > *,
body.qal-gate .monaco-workbench .part.titlebar .titlebar-right > *:not(.window-controls-container) {
	display: none !important;
}
QAL_EOF
grep -q 'body.qal-gate .monaco-workbench .part.titlebar' src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css || { echo "QAL patch failed: sign-up screen title bar"; exit 1; }
grep -q "classList.add('qal-gate')" src/vs/workbench/browser/actions/layoutActions.ts || { echo "QAL patch failed: sign-up screen class"; exit 1; }

# 2b2) No separate "Agents" window. VS Code's Agents window has its own GitHub/Google/Apple sign-in and the VS Code logo. In QAL Studio every
#      entry (command, key, menu, title bar) opens the QAL Agent instead: an extension panel that needs the QAL account (it shows the QAL
#      sign-up screen when there is none) and has the QAL logo. The main process asks the window to run the command "qal.openAgent".
awk '
  /^\tasync openAgentsWindow\(windowId: number \| undefined, options\?: IOpenAgentsWindowOptions\): Promise<void> \{/ {
    print "\tasync openAgentsWindow(_windowId: number | undefined, _options?: IOpenAgentsWindowOptions): Promise<void> {"
    print "\t\t// QAL Studio: no separate Agents window. Open the QAL Agent (needs the QAL account) in the window the person is working in."
    print "\t\tconst qalTarget = this.windowsMainService.getFocusedWindow() || this.windowsMainService.getLastActiveWindow();"
    print "\t\tif (qalTarget) {"
    print "\t\t\tqalTarget.sendWhenReady('"'"'vscode:runAction'"'"', CancellationToken.None, { id: '"'"'qal.openAgent'"'"', from: '"'"'qal'"'"' });"
    print "\t\t\tqalTarget.focus();"
    print "\t\t}"
    print "\t}"
    skip = 1; next }
  skip && /^\t\}$/ { skip = 0; next }
  !skip { print }
' src/vs/platform/native/electron-main/nativeHostMainService.ts > nativeHostMainService.qal.tmp && mv nativeHostMainService.qal.tmp src/vs/platform/native/electron-main/nativeHostMainService.ts
grep -q "id: 'qal.openAgent'" src/vs/platform/native/electron-main/nativeHostMainService.ts || { echo "QAL patch failed: Agents window redirect"; exit 1; }
if grep -q "windowsMainService.openAgentsWindow" src/vs/platform/native/electron-main/nativeHostMainService.ts; then echo "QAL patch failed: Agents window still opens"; exit 1; fi

# 2b3) Also cover the other ways in: --agents (Windows taskbar jump list), links, start-up restore.
awk '
  { print }
  /this\.logService\.trace\(.windowsManager#openAgentsWindow.\);/ {
    print "\t\tconst qalOnly: boolean = true;"
    print "\t\tif (qalOnly) {"
    print "\t\t\tconst qalWindows = await this.open({ ...openConfig, cli: { ...openConfig.cli, agents: false } });"
    print "\t\t\tqalWindows[0]?.sendWhenReady('"'"'vscode:runAction'"'"', CancellationToken.None, { id: '"'"'qal.openAgent'"'"', from: '"'"'qal'"'"' });"
    print "\t\t\treturn qalWindows;"
    print "\t\t}"
  }
' src/vs/platform/windows/electron-main/windowsMainService.ts > qal.tmp && mv qal.tmp src/vs/platform/windows/electron-main/windowsMainService.ts
sed -i -E "s/(isSessionsWindow: isWorkspaceIdentifier\(options\.workspace\).*),$/\1 \&\& process.execPath === '',/" src/vs/platform/windows/electron-main/windowsMainService.ts
sed -i "/\/\/ Agents Window (hidden when AI features are disabled)/{n;s/ !== true) {/ !== true \&\& process.execPath === '') {/}" src/vs/platform/workspaces/electron-main/workspacesHistoryMainService.ts
grep -q "const qalOnly" src/vs/platform/windows/electron-main/windowsMainService.ts || { echo "QAL patch failed: openAgentsWindow"; exit 1; }
grep -q "isSessionsWindow: isWorkspaceIdentifier.*execPath" src/vs/platform/windows/electron-main/windowsMainService.ts || { echo "QAL patch failed: sessions restore"; exit 1; }
grep -q "!== true && process.execPath" src/vs/platform/workspaces/electron-main/workspacesHistoryMainService.ts || { echo "QAL patch failed: jump list"; exit 1; }

# 2c) Hide the stock AI UI (Copilot-based Chat and the Agents window). QAL Studio has its own agent (the QAL extension, "QAL: Open
#     Agent"), so "Disable and hide built-in AI features" (chat.disableAIFeatures) is turned on by default. Desktop VS Code does not
#     read configurationDefaults from product.json, so the default is changed in the source. People can still turn it off.
replace '/\[ChatAIDisabledSettingId\]: \{/,/\},/ s#default: false,#default: true,#' src/vs/workbench/contrib/chat/browser/chat.shared.contribution.ts
awk '/\[ChatAIDisabledSettingId\]: \{/{f=1} f&&/default: true,/{ok=1} f&&/\},/{f=0} END{exit !ok}' src/vs/workbench/contrib/chat/browser/chat.shared.contribution.ts || { echo "QAL patch failed: stock AI UI default"; exit 1; }
# 3) No Accounts icon in the title bar until QAL accounts exist.
replace 's#(ACCOUNTS_VISIBILITY_PREFERENCE_KEY, StorageScope\.PROFILE, )true\)#\1false)#' src/vs/workbench/browser/parts/globalCompositeBar.ts
grep -q 'StorageScope.PROFILE, false' src/vs/workbench/browser/parts/globalCompositeBar.ts || { echo "QAL patch failed: accounts icon"; exit 1; }

# QAL Studio: classic flat layout (straight edges, no floating rounded panels), like Cursor.
# NOTE: product.json "configurationDefaults" is not read by desktop VS Code, so defaults are changed in the source.
replace "/\\[LayoutSettings\\.MODERN_UI\\]: \\{/,/\\},/ s#.default.: true,#\\x27default\\x27: false,#" src/vs/workbench/browser/workbench.contribution.ts
# No layout-control buttons in the title bar (the sidebar toggle next to the arrows replaces them).
replace "/\\[LayoutSettings\\.LAYOUT_ACTIONS\\]: \\{/,/\\},/ s#.default.: true,#\\x27default\\x27: false,#" src/vs/workbench/browser/workbench.contribution.ts
test "$(grep -c "'default': false," src/vs/workbench/browser/workbench.contribution.ts)" -ge 2 || { echo "QAL patch failed: flat layout defaults"; exit 1; }
# QAL themes are the default dark/light themes (they are registered by the build workflow, see embed-themes.js).
replace "s#COLOR_THEME_DARK = .Dark 2026.;#COLOR_THEME_DARK = \\x27QAL Dark\\x27;#" src/vs/workbench/services/themes/common/workbenchThemeService.ts
replace "s#COLOR_THEME_LIGHT = .Light 2026.;#COLOR_THEME_LIGHT = \\x27QAL Light\\x27;#" src/vs/workbench/services/themes/common/workbenchThemeService.ts
grep -q "COLOR_THEME_DARK = 'QAL Dark'" src/vs/workbench/services/themes/common/workbenchThemeService.ts || { echo "QAL patch failed: default theme"; exit 1; }

replace 's|Microsoft Corporation|ANUNEX|' build/lib/electron.ts
replace 's|([0-9]) Microsoft|\1 VSCodium|' build/lib/electron.ts

if [[ "${OS_NAME}" == "linux" ]]; then
  # microsoft adds their apt repo to sources
  # unless the app name is code-oss
  # as we are renaming the application to vscodium
  # we need to edit a line in the post install template
  if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
    sed -i "s/code-oss/codium-insiders/" resources/linux/debian/postinst.template
  else
    sed -i "s/code-oss/codium/" resources/linux/debian/postinst.template
  fi

  # fix the packages metadata
  # code.appdata.xml
  sed -i 's|Visual Studio Code|VSCodium|g' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com/home/home-screenshot-linux-lg.png|https://vscodium.com/img/vscodium.png|' resources/linux/code.appdata.xml
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/code.appdata.xml

  # control.template
  sed -i 's|Microsoft Corporation <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium/graphs/contributors|'  resources/linux/debian/control.template
  sed -i 's|Visual Studio Code|VSCodium|g' resources/linux/debian/control.template
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/debian/control.template
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/debian/control.template

  # code.spec.template
  sed -i 's|Microsoft Corporation|VSCodium Team|' resources/linux/rpm/code.spec.template
  sed -i 's|Visual Studio Code Team <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium/graphs/contributors|' resources/linux/rpm/code.spec.template
  sed -i 's|Visual Studio Code|VSCodium|' resources/linux/rpm/code.spec.template
  sed -i 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/rpm/code.spec.template
  sed -i 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/rpm/code.spec.template

  # snapcraft.yaml
  sed -i 's|Visual Studio Code|VSCodium|' resources/linux/rpm/code.spec.template
elif [[ "${OS_NAME}" == "windows" ]]; then
  # code.iss
  sed -i 's|https://code.visualstudio.com|https://github.com/ANUNEX-labs|' build/win32/code.iss
  sed -i 's|Microsoft Corporation|ANUNEX|' build/win32/code.iss
fi

cd ..
