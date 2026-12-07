$cmds = @('git','code','java','javac','py','node','npm.cmd')
foreach ($c in $cmds) {
  if (Get-Command $c -ErrorAction SilentlyContinue) { Write-Host "$c : encontrado"; & $c $(if ($c -in @("java","javac")) { "-version" } else { "--version" }) 2>&1 } else { Write-Host "$c : ausente" }
}
