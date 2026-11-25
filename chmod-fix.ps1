$Targets = "root/apps", "root/defaults"

foreach ($Target in $Targets) {
  Get-ChildItem -Path $Target -Recurse |
    Where-Object { -not $_.PSIsContainer } |
    ForEach-Object {
      echo $_.FullName
      git update-index --chmod=+x $_.FullName
    }
}
