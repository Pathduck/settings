# Powershell default profile
# Change the prompt
#function prompt {
#	Write-Host ("PS " + $($executionContext.SessionState.Path.CurrentLocation)+$(">" * ($nestedPromptLevel + 1)) )
#	return "> "
#}

# Envvars
$env:GREP_COLORS="ms=30;43:fn=94"
$env:LESS="-iRM --use-color"
$env:LYNX_CFG="~/.config/lynx/lynx.cfg"
$env:EDITOR="nano"

# PSReadLine
Set-PSReadLineOption -BellStyle Visual
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineKeyHandler -Key Tab -Function Complete
Set-PSReadLineKeyHandler -Key Ctrl+m -Function CaptureScreen
Set-PSReadLineKeyHandler -Key Ctrl+d -Function DeleteCharOrExit
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Shift+PageUp -ScriptBlock { Push-Location ..; [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt() }
Set-PSReadLineKeyHandler -Key Shift+PageDown -ScriptBlock { Pop-Location; [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt() }

# Posh Git
$Env:POSHGIT_CYGWIN_WARNING = $false
Import-Module posh-git
$GitPromptSettings.AnsiConsole = $true
$GitPromptSettings.DefaultPromptBeforeSuffix.Text = '`n'
$GitPromptSettings.DefaultPromptAbbreviateHomeDirectory = $true
$GitPromptSettings.DefaultPromptPath.ForegroundColor = 'LimeGreen'
$GitPromptSettings.DefaultPromptSuffix.ForegroundColor = 'Lime'

# AdvancedHistory
Import-Module AdvancedHistory
Enable-AdvancedHistory 'Ctrl+Shift+UpArrow'

# Functions
function start-ssh-pageant { $env:SSH_AUTH_SOCK="$env:USERPROFILE\.ssh\agent\.ssh-pageant-$env:USERNAME"; & ssh-pageant -qra "$env:SSH_AUTH_SOCK" }
function sslscan { & d:\bin\tools\sslscan.exe --no-cipher-details --no-ciphersuites --no-compression --no-fallback --no-groups --no-heartbleed --no-renegotiation @args }
function js { & jotta-share.cmd @args }

 if (get-command git) {
	# Git aliases
	del -force alias:gc
	del -force alias:gl
	function git-status { & git status @args }; Set-Alias "gs" "git-status"
	function git-commit { & git commit @args }; Set-Alias "gc" "git-commit"
	function git-diff { & git diff @args }; Set-Alias "gd" "git-diff"
	function git-add-all { & git add -A @args }; Set-Alias "ga" "git-add-all"
	function git-log { & git hist @args }; Set-Alias "gl" "git-log"
	function git-whatchanged { & git hist --raw --no-merges @args }; Set-Alias "gw" "git-whatchanged"

	# Delete default PS aliases
	del -force alias:cat
	del -force alias:clear
	del -force alias:cp
	del -force alias:diff
	del -force alias:echo
	del -force alias:kill
	del -force alias:mv
	del -force alias:ps
	del -force alias:pwd
	del -force alias:rm
	del -force alias:sleep
	del -force alias:tee
	del -force alias:curl
	del -force alias:wget

	# Bash functions
	del -force alias:ls
	function ls { & ls.exe --color=auto --group-directories-first @args };
	function ll { & ls.exe -l --color=auto --group-directories-first @args };
	function la { & ls.exe -la --color=auto --group-directories-first @args };
	function grep { $input | & grep.exe --color --ignore-case @args };
	function cp { & cp.exe -i @args };
	function mv { & mv.exe -i @args };
	function rm { & rm.exe -i @args };
}
