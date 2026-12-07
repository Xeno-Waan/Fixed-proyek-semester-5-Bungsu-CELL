@echo off
setlocal

:: ---------------------------------------------------------------------------
:: Backend Execution Prompt (Windows Batch) for Bungsu Cell
:: ---------------------------------------------------------------------------
:: This script sets up the environment, runs DB migrations, and starts the Express server.
:: It assumes `mysql` client is in the PATH and MySQL credentials are defined in a .env file
:: located in the same directory. Adjust paths or commands if needed.

:: Load environment variables from .env (simple key=value parsing)
if exist .env (
  for /f "usebackq tokens=1,* delims==" %%A in (`type .env`) do (
    set "%%A=%%B"
  )
)

:: Install npm dependencies (run once or when package.json changes)
echo Installing npm dependencies...
npm install

:: Run database schema and seed scripts
if defined DB_HOST if defined DB_USER if defined DB_PASSWORD if defined DB_NAME (
  echo Applying database schema...
  mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < db\schema.sql

  echo Seeding dummy data...
  mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < db\seed.sql
) else (
  echo WARNING: Database environment variables not set. Skipping migrations.
)

:: Start development server (nodemon) or production server
if "%1"=="prod" (
  echo Starting production server...
  npm start
) else (
  echo Starting development server (nodemon)...
  npm run dev
)

endlocal
:: Backend Execution Prompt (Windows Batch) for Bungsu Cell
:: Helper Script: Setup DB & Jalankan Backend Bungsu Cell (Windows CMD)
:: Catatan: Untuk prompt eksekusi AI bertahap, lihat PROMPT_EXECUTION.md

:: This script sets up the environment, runs DB migrations, and starts the Express server.
:: It assumes `mysql` client is in the PATH and MySQL credentials are defined in a .env file
:: located in the same directory. Adjust paths or commands if needed.

:: Load environment variables from .env (simple key=value parsing)

  for /f "usebackq tokens=1,* delims==" %%A in (`type .env`) do (
    set "%%A=%%B"
  for /f "usebackq tokens=1,* delims==" %%A in (".env") do (
    if not "%%A"=="" (
      echo %%A | findstr /b "#" >nul || set "%%A=%%B"
    )



:: Install npm dependencies (run once or when package.json changes)

npm install
call npm install
if errorlevel 1 exit /b 1

:: Run database schema and seed scripts
if defined DB_HOST if defined DB_USER if defined DB_PASSWORD if defined DB_NAME (
if defined DB_HOST if defined DB_USER if defined DB_NAME (

  mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < db\schema.sql

  echo Seeding dummy data...
  mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < db\seed.sql
  if defined DB_PASSWORD (
    mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% < db\schema.sql
    echo Seeding dummy data...
    mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < db\seed.sql
  ) else (
    mysql -h %DB_HOST% -u %DB_USER% < db\schema.sql
    echo Seeding dummy data...
    mysql -h %DB_HOST% -u %DB_USER% %DB_NAME% < db\seed.sql
  )

  echo WARNING: Database environment variables not set. Skipping migrations.
  echo WARNING: DB_HOST, DB_USER, atau DB_NAME belum diatur di .env. Melewati migrasi DB.


:: Start development server (nodemon) or production server




  echo Starting development server (nodemon)...
  echo Starting development server...