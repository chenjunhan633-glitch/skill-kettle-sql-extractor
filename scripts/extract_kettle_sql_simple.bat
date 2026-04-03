@echo off
REM extract_kettle_sql_simple.bat
REM Kettle SQL提取脚本（只要SQL文件模式）- Windows版本
REM 用法：extract_kettle_sql_simple.bat <源目录> <目标目录>

setlocal enabledelayedexpansion

REM 检查参数
if "%~1"=="" (
    echo 用法: %~nx0 ^<源目录^> ^<目标目录^>
    echo 示例: %~nx0 "C:\Users\13802\Desktop\DWS\MAINTENANCE" "C:\Users\13802\Desktop\DWS原sql提取\MAINTENANCE"
    echo.
    echo 功能：
    echo   1. 提取源目录中所有Kettle作业(.kjb/.ktr)的SQL
    echo   2. 只生成SQL文件，不生成其他文件
    echo   3. 将SQL文件保存到目标目录
    goto :eof
)

set "SOURCE_DIR=%~1"
set "TARGET_DIR=%~2"

REM 检查源目录是否存在
if not exist "%SOURCE_DIR%" (
    echo 错误：源目录不存在: %SOURCE_DIR%
    goto :eof
)

REM 创建目标目录
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"

REM 切换到目标目录
cd /d "%TARGET_DIR%"

REM 查找Kettle文件
set FILE_COUNT=0
set SUCCESS_COUNT=0
set FAIL_COUNT=0

echo 正在搜索Kettle文件...
for /r "%SOURCE_DIR%" %%f in (*.kjb *.ktr) do (
    set /a FILE_COUNT+=1
    set "FILE_PATH=%%f"
    set "FILE_NAME=%%~nxf"
    
    echo 处理: !FILE_NAME!
    
    REM 使用简化输出模式提取SQL
    python3 "%~dp0merge_kettle_sql.py" "!FILE_PATH!" --simple-output >nul 2>&1
    if !errorlevel! equ 0 (
        echo   ✅ 成功
        set /a SUCCESS_COUNT+=1
    ) else (
        echo   ❌ 失败
        set /a FAIL_COUNT+=1
    )
)

REM 统计生成的SQL文件
set SQL_COUNT=0
for %%f in (*_merged_detailed.sql) do set /a SQL_COUNT+=1

echo.
echo ================================
echo 提取完成！
echo ================================
echo 源目录: %SOURCE_DIR%
echo 目标目录: %TARGET_DIR%
echo 处理文件: %FILE_COUNT% 个
echo 成功: %SUCCESS_COUNT% 个
echo 失败: %FAIL_COUNT% 个
echo 生成的SQL文件: %SQL_COUNT% 个
echo.
echo 生成的SQL文件列表：
dir *_merged_detailed.sql /b
echo.
echo 注意事项：
echo 1. 只生成了SQL文件，没有HTML报告、JSON总结等额外文件
echo 2. SQL保持原样，未做任何修改
echo 3. 每个Kettle作业对应一个SQL文件
echo 4. 文件名格式: job_作业名称_merged_detailed.sql

endlocal