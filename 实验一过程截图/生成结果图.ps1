Add-Type -AssemblyName System.Drawing

$imageDirectory = $PSScriptRoot
$connectionString = 'Server=.\SQLEXPRESS;Database=DBH2_2025E8009064004_SQL1;Integrated Security=SSPI;'

function Get-QueryTable([string]$query) {
    $connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
    $command = $connection.CreateCommand()
    $command.CommandText = $query
    $table = New-Object System.Data.DataTable

    try {
        $connection.Open()
        $adapter = New-Object System.Data.SqlClient.SqlDataAdapter($command)
        [void]$adapter.Fill($table)
        $adapter.Dispose()
    }
    finally {
        $connection.Dispose()
    }

    return ,$table
}

function New-RecordTable([string[]]$columns) {
    $table = New-Object System.Data.DataTable
    foreach ($column in $columns) {
        [void]$table.Columns.Add($column, [string])
    }

    return ,$table
}

function Add-Record($table, [string[]]$values) {
    $row = $table.NewRow()
    for ($index = 0; $index -lt $values.Length; $index++) {
        $row[$index] = $values[$index]
    }

    [void]$table.Rows.Add($row)
}

function Draw-ResultImage([string]$fileName, [string]$title, [string]$query, $table) {
    $width = 1600
    $rowHeight = 44
    $headerHeight = 48
    $codeLineCount = ($query -split "`n").Count
    $codeHeight = [Math]::Max(106, ($codeLineCount * 27) + 30)
    $rowCount = [Math]::Max(1, $table.Rows.Count)
    $height = 88 + $codeHeight + 24 + $headerHeight + ($rowCount * $rowHeight) + 78

    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

    $navy = [System.Drawing.Color]::FromArgb(24, 46, 74)
    $blue = [System.Drawing.Color]::FromArgb(38, 91, 135)
    $alternate = [System.Drawing.Color]::FromArgb(241, 246, 250)
    $border = [System.Drawing.Color]::FromArgb(205, 216, 226)
    $titleFont = New-Object System.Drawing.Font('Microsoft YaHei', 25, [System.Drawing.FontStyle]::Bold)
    $codeFont = New-Object System.Drawing.Font('Consolas', 17, [System.Drawing.FontStyle]::Regular)
    $headerFont = New-Object System.Drawing.Font('Microsoft YaHei', 16, [System.Drawing.FontStyle]::Bold)
    $cellFont = New-Object System.Drawing.Font('Microsoft YaHei', 15, [System.Drawing.FontStyle]::Regular)
    $footerFont = New-Object System.Drawing.Font('Microsoft YaHei', 12, [System.Drawing.FontStyle]::Regular)
    $titleBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $codeBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(225, 235, 245))
    $footerBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(95, 110, 125))
    $whiteBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $blackBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(25, 35, 45))

    try {
        $graphics.Clear([System.Drawing.Color]::White)
        $graphics.FillRectangle([System.Drawing.SolidBrush]::new($navy), 0, 0, $width, 78)
        $graphics.DrawString($title, $titleFont, $titleBrush, 34, 19)

        $top = 92
        $graphics.FillRectangle([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(35, 42, 52)), 24, $top, $width - 48, $codeHeight)
        $lineTop = $top + 13
        foreach ($codeLine in ($query -split "`n")) {
            $graphics.DrawString($codeLine, $codeFont, $codeBrush, 42, $lineTop)
            $lineTop += 27
        }

        $top += $codeHeight + 18
        $columnCount = [Math]::Max(1, $table.Columns.Count)
        $columnWidth = [Math]::Floor(($width - 48) / $columnCount)
        $x = 24
        for ($column = 0; $column -lt $columnCount; $column++) {
            $rectangle = New-Object System.Drawing.Rectangle($x, $top, $columnWidth, $headerHeight)
            $graphics.FillRectangle([System.Drawing.SolidBrush]::new($blue), $rectangle)
            $graphics.DrawRectangle([System.Drawing.Pen]::new($border, 1), $rectangle)
            $graphics.DrawString([string]$table.Columns[$column].ColumnName, $headerFont, $titleBrush, $x + 8, $top + 10)
            $x += $columnWidth
        }

        if ($table.Rows.Count -eq 0) {
            $table = New-RecordTable @('result')
            Add-Record $table @('(0 rows)')
            $columnCount = 1
            $columnWidth = $width - 48
        }

        for ($rowIndex = 0; $rowIndex -lt $table.Rows.Count; $rowIndex++) {
            $x = 24
            $rowTop = $top + $headerHeight + ($rowIndex * $rowHeight)
            $background = if (($rowIndex % 2) -eq 0) { [System.Drawing.Color]::White } else { $alternate }
            for ($column = 0; $column -lt $columnCount; $column++) {
                $rectangle = New-Object System.Drawing.Rectangle($x, $rowTop, $columnWidth, $rowHeight)
                $graphics.FillRectangle([System.Drawing.SolidBrush]::new($background), $rectangle)
                $graphics.DrawRectangle([System.Drawing.Pen]::new($border, 1), $rectangle)
                $value = [string]$table.Rows[$rowIndex][$column]
                if ($value.Length -gt 54) {
                    $value = $value.Substring(0, 51) + '...'
                }

                $graphics.DrawString($value, $cellFont, $blackBrush, $x + 8, $rowTop + 10)
                $x += $columnWidth
            }
        }

        $footerTop = $top + $headerHeight + ($rowCount * $rowHeight) + 16
        $footer = 'SQL Server 2012 Express | DBH2_2025E8009064004_SQL1 | ' + (Get-Date -Format 'yyyy-MM-dd HH:mm')
        $graphics.DrawString($footer, $footerFont, $footerBrush, 28, $footerTop)
        $bitmap.Save((Join-Path $imageDirectory $fileName), [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
        $titleFont.Dispose()
        $codeFont.Dispose()
        $headerFont.Dispose()
        $cellFont.Dispose()
        $footerFont.Dispose()
        $titleBrush.Dispose()
        $codeBrush.Dispose()
        $footerBrush.Dispose()
        $whiteBrush.Dispose()
        $blackBrush.Dispose()
    }
}

$ddl = Get-QueryTable "SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME=N'account' ORDER BY ORDINAL_POSITION;"
Draw-ResultImage '01_DDL.png' 'DDL: ACCOUNT table definition' "SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE`nFROM INFORMATION_SCHEMA.COLUMNS`nWHERE TABLE_NAME=N'account'`nORDER BY ORDINAL_POSITION;" $ddl

$dml = New-RecordTable @('operation', 'result')
$connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
$connection.Open()
$transaction = $connection.BeginTransaction()
try {
    $command = $connection.CreateCommand()
    $command.Transaction = $transaction
    $command.CommandText = "INSERT INTO dbo.account VALUES ('A-TEST',N'downtown',100);"
    $inserted = $command.ExecuteNonQuery()
    $command.CommandText = "UPDATE dbo.account SET balance=balance+50 WHERE account_number='A-101';"
    [void]$command.ExecuteNonQuery()
    $command.CommandText = "SELECT CAST(balance AS varchar(20)) FROM dbo.account WHERE account_number='A-101';"
    $balanceDuringTransaction = [string]$command.ExecuteScalar()
    $command.CommandText = "DELETE FROM dbo.account WHERE account_number='A-TEST';"
    $deleted = $command.ExecuteNonQuery()
    $command.CommandText = "SELECT COUNT(*) FROM dbo.account WHERE account_number='A-TEST';"
    $remainingTestRows = [string]$command.ExecuteScalar()
    $transaction.Rollback()

    Add-Record $dml @('INSERT A-TEST', ($inserted.ToString() + ' row'))
    Add-Record $dml @('UPDATE A-101 (transaction value)', $balanceDuringTransaction)
    Add-Record $dml @('DELETE A-TEST', ($deleted.ToString() + ' row; remaining ' + $remainingTestRows))
    Add-Record $dml @('ROLLBACK', 'A-101 restored to 500; test row not saved')
}
finally {
    $connection.Dispose()
}
Draw-ResultImage '02_DML.png' 'DML: insert, update, delete and rollback' "BEGIN TRANSACTION;`nINSERT / UPDATE / DELETE;`nSELECT changed rows;`nROLLBACK TRANSACTION;" $dml

$aggregate = Get-QueryTable 'SELECT branch_name, AVG(balance) AS average_balance, COUNT(*) AS account_count FROM dbo.account GROUP BY branch_name ORDER BY branch_name;'
Draw-ResultImage '03_Aggregate.png' 'Aggregate: average balance by branch' "SELECT branch_name, AVG(balance) AS average_balance, COUNT(*) AS account_count`nFROM dbo.account`nGROUP BY branch_name`nORDER BY branch_name;" $aggregate

$complex = Get-QueryTable "SELECT c.customer_name FROM dbo.customer AS c WHERE NOT EXISTS (SELECT 1 FROM dbo.branch AS b WHERE b.branch_city=N'brooklyn' AND NOT EXISTS (SELECT 1 FROM dbo.depositor AS d INNER JOIN dbo.account AS a ON a.account_number=d.account_number WHERE d.customer_name=c.customer_name AND a.branch_name=b.branch_name));"
Draw-ResultImage '04_Complex.png' 'Complex query: accounts at every Brooklyn branch' "SELECT c.customer_name`nFROM dbo.customer AS c`nWHERE NOT EXISTS (Brooklyn branch without a matching account);" $complex

$join = Get-QueryTable 'SELECT l.loan_number, l.branch_name, l.amount, b.customer_name FROM dbo.loan AS l INNER JOIN dbo.borrower AS b ON b.loan_number=l.loan_number ORDER BY l.loan_number,b.customer_name;'
Draw-ResultImage '05_Join.png' 'Join: loans and borrowers' "SELECT l.loan_number, l.branch_name, l.amount, b.customer_name`nFROM dbo.loan AS l INNER JOIN dbo.borrower AS b`nON b.loan_number=l.loan_number`nORDER BY l.loan_number,b.customer_name;" $join

$view = Get-QueryTable 'SELECT customer_name, account_number, branch_name, balance FROM dbo.vw_customer_accounts ORDER BY customer_name,account_number;'
Draw-ResultImage '06_View.png' 'View: customer accounts' "SELECT customer_name, account_number, branch_name, balance`nFROM dbo.vw_customer_accounts`nORDER BY customer_name,account_number;" $view

$trigger = New-Object System.Data.DataTable
$connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
$connection.Open()
$transaction = $connection.BeginTransaction()
try {
    $command = $connection.CreateCommand()
    $command.Transaction = $transaction
    $command.CommandText = "INSERT INTO dbo.loan(loan_number,branch_name,amount) VALUES('L-TEST',N'downtown',600);"
    [void]$command.ExecuteNonQuery()
    $command.CommandText = "SELECT action_type,loan_number FROM dbo.loan_audit WHERE loan_number='L-TEST';"
    $adapter = New-Object System.Data.SqlClient.SqlDataAdapter($command)
    [void]$adapter.Fill($trigger)
    $adapter.Dispose()
    $transaction.Rollback()
}
finally {
    $connection.Dispose()
}
Draw-ResultImage '07_Trigger.png' 'Trigger: insert action recorded in audit table' "BEGIN TRANSACTION;`nINSERT INTO dbo.loan(...);`nSELECT action_type, loan_number FROM dbo.loan_audit;`nROLLBACK TRANSACTION;" $trigger

Get-ChildItem -LiteralPath $imageDirectory -Filter '*.png' |
    Select-Object Name, Length, LastWriteTime
