# Do 45 giay dau sau khi mo app (Thu vien, Them, Cap nhat), lap $lan lan, cung mot trinh tu cho moi ban dung.
param([string]$ban='r2',[int]$lan=3)
. "$PSScriptRoot\note9_074_lib.ps1"
$out="$Ev\do_mo_app_$ban.txt"
function Say($m){ $m; $m | Out-File $out -Append -Encoding utf8 }
Say "== $ban $(Get-Date -Format HH:mm:ss)"
1..$lan | %{
  $t=Measure-N9ColdStart; $sw=[Diagnostics.Stopwatch]::StartNew(); Start-Sleep 3
  Say ("lan {0}: khoi dong {1} ms" -f $_,$t)
  Say ("  {0,4:N0}s cuon Thu vien  {1}" -f $sw.Elapsed.TotalSeconds,(Measure-N9Swipe))
  Say ("  {0,4:N0}s mo Them        {1}" -f $sw.Elapsed.TotalSeconds,(Measure-N9Open 1250 2660))
  Say ("  {0,4:N0}s cuon Them      {1}" -f $sw.Elapsed.TotalSeconds,(Measure-N9Swipe 4))
  Say ("  {0,4:N0}s mo Cap nhat    {1}" -f $sw.Elapsed.TotalSeconds,(Measure-N9Open 440 2680))
  Say ("  {0,4:N0}s cuon Cap nhat  {1}" -f $sw.Elapsed.TotalSeconds,(Measure-N9Swipe))
  if($_ -eq 1){ Save-N9Shot "do_$ban" | Out-Null }
  Say ("  {0,4:N0}s xong" -f $sw.Elapsed.TotalSeconds)
}
