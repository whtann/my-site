# Usage: .\new-post.ps1 "My post title" [tag1 tag2 ...]
# Creates content/blog/YYYY-MM-DD-my-post-title.md with the title, date and tags filled in.
param(
    [Parameter(Mandatory = $true, Position = 0)] [string]$Title,
    [Parameter(ValueFromRemainingArguments = $true)] [string[]]$Tags = @()
)
$ErrorActionPreference = "Stop"

$today = Get-Date -Format "yyyy-MM-dd"
$slug = ($Title.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
$file = Join-Path $PSScriptRoot "content\blog\$today-$slug.md"

if (Test-Path -LiteralPath $file) {
    Write-Host "Already exists: $file"
    exit 1
}

# Escape backslashes and double quotes for TOML.
$safeTitle = $Title.Replace('\', '\\').Replace('"', '\"')
$tagList = ($Tags | Where-Object { $_ } | ForEach-Object { "`"$_`"" }) -join ", "

$post = "+++`ntitle = `"$safeTitle`"`ndate = $today`n[taxonomies]`ntags = [$tagList]`n+++`n`n"
[System.IO.File]::WriteAllText($file, $post)

Write-Host "Created $file"
