# Enforces software-{verb}-{output} naming across skills, schemas, artifacts, and pipeline.yaml (step IDs equal {output} except those in $stepIds).
$root = Split-Path -Parent $PSScriptRoot
$errors = New-Object System.Collections.Generic.List[string]
$outputs = @{}

foreach ($dir in Get-ChildItem (Join-Path $root '.github/skills') -Directory) {
    if ($dir.Name -notmatch '^software-([a-z]+)-([a-z]+)$') {
        $errors.Add("Skill '$($dir.Name)' does not match software-{verb}-{output}"); continue
    }
    $output = $Matches[2]
    $outputs[$output] = $dir.Name
    $skillFile = Join-Path $dir.FullName 'SKILL.md'
    if (-not (Test-Path $skillFile)) { $errors.Add("$($dir.Name): missing SKILL.md"); continue }
    $text = Get-Content $skillFile -Raw
    if ($text -notmatch "(?m)^name: $($dir.Name)\s*$") { $errors.Add("$($dir.Name): SKILL.md name does not match directory") }
    if ($text -notmatch [regex]::Escape("contracts/software/$output.schema.yaml")) { $errors.Add("$($dir.Name): SKILL.md must reference contracts/software/$output.schema.yaml") }
    if (-not (Test-Path (Join-Path $dir.FullName "$($dir.Name)-ec.md"))) { $errors.Add("$($dir.Name): missing $($dir.Name)-ec.md") }
    $schema = Join-Path $root "contracts/software/$output.schema.yaml"
    if (-not (Test-Path $schema)) { $errors.Add("$($dir.Name): missing contracts/software/$output.schema.yaml") }
    elseif ((Get-Content $schema -Raw) -notmatch "(?m)^  skill:\s*\r?\n\s+const: $($dir.Name)\s*$") { $errors.Add("$output.schema.yaml: skill const must be $($dir.Name)") }
}

foreach ($schema in Get-ChildItem (Join-Path $root 'contracts/software') -Filter '*.schema.yaml') {
    $output = $schema.Name -replace '\.schema\.yaml$', ''
    if (-not $outputs.ContainsKey($output)) { $errors.Add("Schema '$($schema.Name)' has no matching skill output") }
}

foreach ($file in Get-ChildItem (Join-Path $root 'runs') -Recurse -Filter '*.yaml' | Where-Object { $_.DirectoryName -match '[\\/]output$' }) {
    $output = $file.BaseName
    if (-not $outputs.ContainsKey($output)) { $errors.Add("Artifact '$($file.FullName.Substring($root.Length + 1))' has no matching skill output"); continue }
    if ((Get-Content $file.FullName -Raw) -notmatch "(?m)^skill: $($outputs[$output])\s*$") { $errors.Add("$($file.Name): skill field must be $($outputs[$output])") }
}

$pipeline = Get-Content (Join-Path $root 'pipeline.yaml') -Raw
# Step IDs that intentionally differ from the skill's {output}.
$stepIds = @{ solution = 'development' }

foreach ($output in $outputs.Keys) {
    $step = if ($stepIds.ContainsKey($output)) { $stepIds[$output] } else { $output }
    if ($pipeline -notmatch "(?m)^  - $step\s*$") { $errors.Add("pipeline.yaml: steps missing '$step'") }
    if ($pipeline -notmatch "(?m)^  ${step}: \.github/skills/$($outputs[$output])\s*$") { $errors.Add("pipeline.yaml: skills.$step must be .github/skills/$($outputs[$output])") }
}

if ($errors.Count) { $errors | ForEach-Object { Write-Error $_ -ErrorAction Continue }; exit 1 }
Write-Output "Naming check passed ($($outputs.Count) skills)."
