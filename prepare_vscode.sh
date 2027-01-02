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
sed -i.bak 's|Editing evolved|Quantum, abstracted.|' src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.ts || true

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
sed -i.bak -E "s/(isSessionsWindow: isWorkspaceIdentifier\(options\.workspace\).*),$/\1 \&\& process.execPath === '',/" src/vs/platform/windows/electron-main/windowsMainService.ts
sed -i.bak 's/"Agents Window"))*/&/; s/localize(.agentsWindow., "Agents Window")/"QAL Agent"/; s/localize(.openAgentsWindowDesc., "Opens the Agents Window")/"Opens QAL Agent"/' src/vs/platform/workspaces/electron-main/workspacesHistoryMainService.ts
grep -q "const qalOnly" src/vs/platform/windows/electron-main/windowsMainService.ts || { echo "QAL patch failed: openAgentsWindow"; exit 1; }
grep -q "isSessionsWindow: isWorkspaceIdentifier.*execPath" src/vs/platform/windows/electron-main/windowsMainService.ts || { echo "QAL patch failed: sessions restore"; exit 1; }
grep -q "title: \"QAL Agent\"" src/vs/platform/workspaces/electron-main/workspacesHistoryMainService.ts || { echo "QAL patch failed: jump list"; exit 1; }

# 2b4) QAL mark in the middle of the window while the editor starts.
cat > qal-splash.ts <<'QALSPLASH'
		const qalLogo = window.document.createElement('img');
		qalLogo.src = 'data:image/png;base64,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';
		qalLogo.style.cssText = 'width:64px;opacity:.72';
		const qalCover = window.document.createElement('div');
		qalCover.style.cssText = 'position:fixed;inset:0;display:flex;align-items:center;justify-content:center;z-index:100000;pointer-events:none;background:#fff';
		if (window.matchMedia('(prefers-color-scheme: dark)').matches) { qalCover.style.background = '#181818'; qalLogo.style.filter = 'invert(1)'; }
		qalCover.appendChild(qalLogo);
		window.document.documentElement.appendChild(qalCover);
		let qalWait: number | undefined;
		const qalDone = () => { qalCover.remove(); qalWatch.disconnect(); };
		const qalWatch = new window.MutationObserver(() => { if (qalWait === undefined && window.document.querySelector('.monaco-workbench .part.editor .editor-group-container')) { qalWait = window.setTimeout(qalDone, 900); } });
		qalWatch.observe(window.document.documentElement, { childList: true, subtree: true });
		window.setTimeout(qalDone, 20000);
QALSPLASH
awk '{ print } /^\tfunction showSplash\(/ { while ((getline line < "qal-splash.ts") > 0) print line }' src/vs/code/electron-browser/workbench/workbench.ts > qal.tmp && mv qal.tmp src/vs/code/electron-browser/workbench/workbench.ts
rm qal-splash.ts
grep -q "const qalLogo" src/vs/code/electron-browser/workbench/workbench.ts || { echo "QAL patch failed: start-up logo"; exit 1; }

# 2b5) A "QAL Agent" button beside the search box in the title bar.
cat >> src/vs/workbench/browser/parts/titlebar/commandCenterControl.ts <<'QALBTN'

MenuRegistry.appendMenuItem(MenuId.CommandCenter, {
	command: { id: 'qal.openAgent', title: 'QAL Agent', icon: { id: 'comment-discussion' } },
	order: 106
});
QALBTN

# 2b6) Ask before closing a window while QAL Agent is working.
cat > src/vs/workbench/browser/qalBusyGuard.ts <<'QALGUARD'
/* QAL: the extension sets the context key qal.agentBusy while a task runs. */
import { Disposable } from '../../base/common/lifecycle.js';
import { IContextKeyService } from '../../platform/contextkey/common/contextkey.js';
import { IDialogService } from '../../platform/dialogs/common/dialogs.js';
import { IWorkbenchContribution, registerWorkbenchContribution2, WorkbenchPhase } from '../common/contributions.js';
import { ILifecycleService } from '../services/lifecycle/common/lifecycle.js';

class QalBusyGuard extends Disposable implements IWorkbenchContribution {
	static readonly ID = 'workbench.contrib.qalBusyGuard';
	constructor(
		@ILifecycleService lifecycleService: ILifecycleService,
		@IContextKeyService contextKeyService: IContextKeyService,
		@IDialogService dialogService: IDialogService
	) {
		super();
		this._register(lifecycleService.onBeforeShutdown(event => {
			if (contextKeyService.getContextKeyValue<boolean>('qal.agentBusy') !== true) { return; }
			event.veto(dialogService.confirm({
				message: 'Agent is still working',
				detail: 'Closing now stops the current task.',
				primaryButton: 'Close'
			}).then(result => !result.confirmed), 'veto.qalAgent');
		}));
	}
}
registerWorkbenchContribution2(QalBusyGuard.ID, QalBusyGuard, WorkbenchPhase.AfterRestored);
QALGUARD
printf "\nimport './browser/qalBusyGuard.js';\n" >> src/vs/workbench/workbench.common.main.ts
grep -q "qalBusyGuard" src/vs/workbench/workbench.common.main.ts || { echo "QAL patch failed: busy guard"; exit 1; }

# 2b7) The QAL Agent's own window looks like a separate app: no VS Code menu, search box, activity bar or status bar. Hiding
#      parts there must not be saved as the person's settings, or the editor window would lose its status bar too.
replace 's#(private updateLegacySettingsFromState<T extends StorageKeyType>\(key: RuntimeStateKey<T>, value: T\): void \{)#\1\n\t\tif (mainWindow.document.body.classList.contains("qal-agent")) { return; }#' src/vs/workbench/browser/layout.ts
grep -q 'classList.contains("qal-agent")' src/vs/workbench/browser/layout.ts || { echo "QAL patch failed: agent window settings guard"; exit 1; }
cat >> src/vs/workbench/browser/actions/layoutActions.ts <<'QAL_EOF'

// QAL Studio: the agent's own window
let qalAgentTabs: IDisposable | undefined;
let qalAgentGuard: IDisposable | undefined;
registerAction2(class QalAgentWindowAction extends Action2 {
	constructor() {
		super({ id: 'qal.workbench.setAgentWindow', title: localize2('qalAgentWindow', "QAL: Agent Window"), f1: false });
	}
	run(accessor: ServicesAccessor, on?: boolean, showTabs?: boolean): void {
		const layout = accessor.get(IWorkbenchLayoutService);
		const groups = accessor.get(IEditorGroupsService);
		const body = layout.mainContainer.ownerDocument.body;
		const chrome = [Parts.ACTIVITYBAR_PART, Parts.STATUSBAR_PART];
		if (on === true) {
			if (!body.classList.contains('qal-agent')) {
				body.classList.add('qal-agent');
				for (const part of [Parts.SIDEBAR_PART, Parts.AUXILIARYBAR_PART, Parts.PANEL_PART, ...chrome]) {
					if (layout.isVisible(part as Parts)) { layout.setPartHidden(true, part as Parts); }
				}
			}
			// Settings changes and view reveals can bring these back, so hide them again.
			qalAgentGuard ??= layout.onDidChangePartVisibility(() => {
				for (const part of chrome) {
					if (layout.isVisible(part as Parts)) { layout.setPartHidden(true, part as Parts); }
				}
			});
			if (showTabs) { qalAgentTabs?.dispose(); qalAgentTabs = undefined; }
			else if (!qalAgentTabs) { qalAgentTabs = groups.mainPart.enforcePartOptions({ showTabs: 'none' }); }
		} else if (body.classList.contains('qal-agent')) {
			qalAgentTabs?.dispose(); qalAgentTabs = undefined;
			qalAgentGuard?.dispose(); qalAgentGuard = undefined;
			for (const part of chrome) { layout.setPartHidden(false, part as Parts); }
			body.classList.remove('qal-agent');
		}
	}
});
QAL_EOF
cat >> src/vs/workbench/browser/parts/titlebar/media/titlebarpart.css <<'QAL_EOF'

/* QAL Studio: the agent window keeps only the window buttons in its title bar */
body.qal-agent .monaco-workbench .part.titlebar .titlebar-left > *:not(.window-controls-container),
body.qal-agent .monaco-workbench .part.titlebar .titlebar-center > *,
body.qal-agent .monaco-workbench .part.titlebar .titlebar-right > *:not(.window-controls-container) {
	visibility: hidden;
}
/* The menu bar and search box set their own visibility, so remove them outright. */
body.qal-agent .monaco-workbench .part.titlebar .menubar,
body.qal-agent .monaco-workbench .part.titlebar .titlebar-center,
body.qal-agent .monaco-workbench .part.activitybar,
body.qal-agent .monaco-workbench .editor-group-container > .editor-group-watermark {
	display: none !important;
}
QAL_EOF
grep -q 'qal.workbench.setAgentWindow' src/vs/workbench/browser/actions/layoutActions.ts || { echo "QAL patch failed: agent window"; exit 1; }

# 2b8) The "QAL Agent" entry in the Windows taskbar and Start menu uses the QAL icon, not VS Code's Agents icon.
if [[ -f resources/win32/sessions.ico ]]; then cp -f resources/win32/code.ico resources/win32/sessions.ico; fi

# 2b9) The start screen of an empty window is part of the editor itself, not a tab that can be closed.
wm=src/vs/workbench/browser/parts/editor/editorGroupWatermark.ts
replace 's#^import \{ CommandsRegistry \} from (.*);#import { CommandsRegistry, ICommandService } from \1;#' "$wm"
replace 's#^([[:space:]]*)clearNode\(this\.shortcuts\);#\1clearNode(this.shortcuts);\n\1if (qalStartScreen(this.shortcuts, this.workbenchState === WorkbenchState.EMPTY, id => this.instantiationService.invokeFunction(a => a.get(ICommandService).executeCommand(id)))) { return; }#' "$wm"
cat >> "$wm" <<'QAL_EOF'

function qalStartScreen(shortcuts: HTMLElement, empty: boolean, run: (id: string) => void): boolean {
	const host = shortcuts.parentElement;
	if (!host) { return false; }
	for (const old of Array.from(host.getElementsByClassName('qal-start'))) { old.remove(); }
	host.classList.toggle('qal-empty', empty);
	if (!empty) { return false; }
	const start = append(host, $('.qal-start'));
	append(start, $('.qal-name')).textContent = 'QAL Studio';
	const grid = append(start, $('.qal-grid'));
	for (const [label, id] of [['Open project', 'workbench.action.files.openFolder'], ['Clone repo', 'git.clone'], ['Connect via SSH', 'qal.connectSsh'], ['Connect GitHub', 'qal.connectGithub']]) {
		const button = append(grid, $('button.qal-card'));
		button.textContent = label;
		button.addEventListener('click', () => run(id));
	}
	return true;
}
QAL_EOF
cat >> src/vs/workbench/browser/parts/editor/media/editorgroupview.css <<'QAL_EOF'

/* QAL Studio start screen */
.monaco-workbench .editor-group-watermark .watermark-container.qal-empty > .letterpress,
.monaco-workbench .editor-group-watermark .watermark-container.qal-empty > .shortcuts { display: none; }
.monaco-workbench .editor-group-watermark .watermark-container.qal-empty { max-width: 440px; max-height: none; }
.monaco-workbench .qal-start { width: 408px; max-width: 100%; margin: auto; pointer-events: auto; }
.monaco-workbench .qal-name { font-size: 28px; font-weight: 700; margin-bottom: 24px; color: var(--vscode-foreground); }
.monaco-workbench .qal-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.monaco-workbench .qal-card { height: 60px; display: flex; align-items: flex-end; padding: 10px 12px; font-family: inherit; font-size: 13px; cursor: pointer; text-align: left; color: var(--vscode-foreground); background: var(--vscode-editorWidget-background); border: 1px solid var(--vscode-widget-border, #8884); border-radius: 6px; }
.monaco-workbench .qal-card:hover { background: var(--vscode-list-hoverBackground); }
QAL_EOF
grep -q 'function qalStartScreen' "$wm" && grep -q 'if (qalStartScreen(' "$wm" || { echo "QAL patch failed: start screen"; exit 1; }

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
    sed -i.bak "s/code-oss/codium-insiders/" resources/linux/debian/postinst.template
  else
    sed -i.bak "s/code-oss/codium/" resources/linux/debian/postinst.template
  fi

  # fix the packages metadata
  # code.appdata.xml
  sed -i.bak 's|Visual Studio Code|VSCodium|g' resources/linux/code.appdata.xml
  sed -i.bak 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/code.appdata.xml
  sed -i.bak 's|https://code.visualstudio.com/home/home-screenshot-linux-lg.png|https://vscodium.com/img/vscodium.png|' resources/linux/code.appdata.xml
  sed -i.bak 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/code.appdata.xml

  # control.template
  sed -i.bak 's|Microsoft Corporation <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium/graphs/contributors|'  resources/linux/debian/control.template
  sed -i.bak 's|Visual Studio Code|VSCodium|g' resources/linux/debian/control.template
  sed -i.bak 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/debian/control.template
  sed -i.bak 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/debian/control.template

  # code.spec.template
  sed -i.bak 's|Microsoft Corporation|VSCodium Team|' resources/linux/rpm/code.spec.template
  sed -i.bak 's|Visual Studio Code Team <vscode-linux@microsoft.com>|VSCodium Team https://github.com/VSCodium/vscodium/graphs/contributors|' resources/linux/rpm/code.spec.template
  sed -i.bak 's|Visual Studio Code|VSCodium|' resources/linux/rpm/code.spec.template
  sed -i.bak 's|https://code.visualstudio.com/docs/setup/linux|https://github.com/VSCodium/vscodium#download-install|' resources/linux/rpm/code.spec.template
  sed -i.bak 's|https://code.visualstudio.com|https://vscodium.com|' resources/linux/rpm/code.spec.template

  # snapcraft.yaml
  sed -i.bak 's|Visual Studio Code|VSCodium|' resources/linux/rpm/code.spec.template
elif [[ "${OS_NAME}" == "windows" ]]; then
  # code.iss
  sed -i.bak 's|https://code.visualstudio.com|https://github.com/ANUNEX-labs|' build/win32/code.iss
  sed -i.bak 's|Microsoft Corporation|ANUNEX|' build/win32/code.iss
fi

# sed -i.bak works with both GNU (Linux, Windows) and BSD (macOS) sed; remove the backups it leaves.
find src build resources -name "*.bak" -type f -delete 2>/dev/null || true

cd ..
