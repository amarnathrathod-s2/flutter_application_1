param(
  [string]$Branch = 'feature/rpm-avatar-proxy'
)

$title = 'Add Ready Player Me proxy, automatic avatars, integration tests, and CI'
$body = Get-Content -Path 'PR_BODY.md' -Raw

git checkout -b $Branch
git add -A
git commit -m $title

if (Get-Command gh -ErrorAction SilentlyContinue) {
  gh pr create --fill --title $title --body "$body"
} else {
  Write-Host "Branch created: $Branch"
  Write-Host "Please push the branch and create a PR manually or install 'gh' to create it automatically:"
  Write-Host "  git push -u origin $Branch"
}
