@echo off
SET GIT_TERMINAL_PROMPT=0
SET GCM_INTERACTIVE=Never
SET GIT_ASKPASS=echo
SET GIT_CONFIG_NOSYSTEM=1
for /f "delims=" %%A in ('git rev-parse --abbrev-ref HEAD') do set CURRENT_BRANCH=%%A
echo Branch: %CURRENT_BRANCH%
echo Soft push: fetch and align with origin (fixes non-fast-forward after failed force push)
git -c credential.helper="" fetch origin --prune
git rev-parse --verify "origin/%CURRENT_BRANCH%" >nul 2>&1
if %errorlevel%==0 (
  git reset --mixed "origin/%CURRENT_BRANCH%"
  if not %errorlevel%==0 (
    echo RESET_TO_ORIGIN_FAILED
    exit /b 1
  )
)
for /f "delims=" %%A in ('cmd /c "git log -1 --format=%%an"') do set USER_NAME=%%A
for /f "delims=" %%A in ('cmd /c "git log -1 --format=%%ae"') do set USER_EMAIL=%%A
echo Soft push commit: bug fixing issues
git config --local --replace-all user.name "%USER_NAME%"
git config --local --replace-all user.email "%USER_EMAIL%"
git config --local credential.helper ""
git add .
git diff --cached --quiet
if %errorlevel%==0 (
  echo No staged changes after reconcile — nothing to push
  exit /b 0
)
git commit -m "bug fixing issues" --no-verify
if not %errorlevel%==0 (
  echo SOFT_COMMIT_FAILED
  exit /b 1
)
git -c credential.helper="" push origin %CURRENT_BRANCH% --no-verify
set PUSH_RESULT=%errorlevel%
@echo on
exit /b %PUSH_RESULT%
