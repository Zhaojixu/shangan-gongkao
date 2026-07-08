param(
    [Parameter(Mandatory=$true)]
    [string]$Query,

    [string]$Category = "",

    [int]$Context = 2,

    [int]$MaxMatches = 80
)

$gongkao = [string]([char]0x516C) + [string]([char]0x8003)
$materialFolder = $gongkao + "-" + [string]([char]0x4E0A) + [string]([char]0x5CB8) + [string]([char]0x8D44) + [string]([char]0x6599) + [string]([char]0x6574) + [string]([char]0x7406)
$root = Join-Path (Join-Path "E:\" $gongkao) $materialFolder
if (-not (Test-Path -LiteralPath $root)) {
    Write-Error "Material root not found: $root"
    exit 1
}

$searchRoot = if ($Category) { Join-Path $root $Category } else { $root }
if (-not (Test-Path -LiteralPath $searchRoot)) {
    Write-Error "Category not found: $searchRoot"
    exit 1
}

$files = Get-ChildItem -LiteralPath $searchRoot -Recurse -Filter *.md
$matches = Select-String -LiteralPath $files.FullName -Pattern $Query -SimpleMatch -Context $Context |
    Select-Object -First $MaxMatches

foreach ($match in $matches) {
    $relative = $match.Path.Substring($root.Length).TrimStart('\')
    "### ${relative}:$($match.LineNumber)"
    if ($match.Context.PreContext) {
        $match.Context.PreContext
    }
    $match.Line
    if ($match.Context.PostContext) {
        $match.Context.PostContext
    }
    ""
}
