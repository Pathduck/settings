@echo off
:: File used for the agent socket
set "SOCKET_FILE=%userprofile%\.ssh\agent\.ssh-agent-%username%"

:: Set Cygwin UNIX path for socket
for /F "delims=" %%p in ('cygpath -u "%SOCKET_FILE%" 2^>nul') do set "SSH_AUTH_SOCK=%%p"

:: Check if the agent is running
for /f "tokens=1-2" %%a in ('tasklist /fi "imagename eq ssh-agent.exe"') do (
	echo %%b | findstr /r /c:"[0-9][0-9]*" >nul
	if not errorlevel 1 (
		set "SSH_AGENT_PID=%%b"
	) else (
		REM Unset in the case a user kills the agent while a session is open
		REM needed to remove the old files and prevent a false message
		set SSH_AGENT_PID=
	)
)

:: Check if PID is set, if not delete socket file
if [%SSH_AGENT_PID%] == []  (
	echo No running agent found.
	if exist "%SOCKET_FILE%" del /a /q "%SOCKET_FILE%" 2>nul
) else (
	echo SSH Agent found at WINPID: %SSH_AGENT_PID%
)

:: Call ssh-add to check for connection
:: RC: 1 = No keys, 2 = No connection
ssh-add -l 1>nul 2>nul
set result=%ERRORLEVEL%
if not %result% == 0 (
	if %result% == 2 (
		REM Delete socket file before starting agent to make sure
		if exist "%SOCKET_FILE%" del /a /q "%SOCKET_FILE%" 2>nul
		REM Start agent and set the envvars
		echo | set /p=Starting ssh-agent:
		for /f "tokens=1-2 delims==;" %%a in ('ssh-agent -a "%SSH_AUTH_SOCK%"') do (
			IF NOT [%%b] == [] set %%a=%%b
		)
		echo. done
	)
:: If no keys call ssh-add, otherwise list them
ssh-add
) else ssh-add -l

:: Cleanup
set "SOCKET_FILE="

echo %cmdcmdline% | findstr /l "\"\"" >nul
if not errorlevel 1 (
	call cmd %*
)
