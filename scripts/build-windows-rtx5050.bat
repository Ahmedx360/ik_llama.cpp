@echo off
setlocal

where cmake >nul 2>nul
if errorlevel 1 (
    echo CMake was not found. Install CMake and make sure it is on PATH.
    exit /b 1
)

where cl >nul 2>nul
if errorlevel 1 (
    echo MSVC was not found. Run this from an x64 Visual Studio Developer Command Prompt.
    exit /b 1
)

where nvcc >nul 2>nul
if errorlevel 1 (
    echo CUDA nvcc was not found. Install CUDA Toolkit 12.8.x and make sure it is on PATH.
    exit /b 1
)

if not defined CUDA_PATH (
    echo CUDA_PATH is not set. Install CUDA Toolkit 12.8.x and open a new command prompt.
    exit /b 1
)

if "%~1"=="" (
    set "BUILD_DIR=%~dp0..\build-windows-rtx5050"
) else (
    set "BUILD_DIR=%~1"
)

cmake -S "%~dp0.." -B "%BUILD_DIR%" -G "Visual Studio 17 2022" -A x64 ^
    -DGGML_NATIVE=ON ^
    -DGGML_CUDA=ON ^
    -DCMAKE_CUDA_ARCHITECTURES=120 ^
    -DLLAMA_BUILD_TESTS=OFF ^
    -DLLAMA_BUILD_EXAMPLES=ON ^
    -DLLAMA_BUILD_SERVER=ON
if errorlevel 1 exit /b 1

cmake --build "%BUILD_DIR%" --config Release --parallel 8 --target llama-cli llama-server
if errorlevel 1 exit /b 1

copy /Y "%CUDA_PATH%\bin\cublas64_12.dll" "%BUILD_DIR%\bin\Release\" >nul
if errorlevel 1 exit /b 1
copy /Y "%CUDA_PATH%\bin\cublasLt64_12.dll" "%BUILD_DIR%\bin\Release\" >nul
if errorlevel 1 exit /b 1
copy /Y "%CUDA_PATH%\bin\cudart64_12.dll" "%BUILD_DIR%\bin\Release\" >nul
if errorlevel 1 exit /b 1

echo.
echo Build complete. Executables are in "%BUILD_DIR%\bin\Release".
