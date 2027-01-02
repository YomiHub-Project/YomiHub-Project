# Đổi hồ sơ Windows để thử mà không đụng thư viện thật. -Mode thu | tra | xem
param([ValidateSet('thu','tra','xem')][string]$Mode='xem')
$d=[Environment]::GetFolderPath('MyDocuments')
$live=Join-Path $d 'YomiHub'; $qa=Join-Path $d 'YomiHub-QA074'; $real=Join-Path $d 'YomiHub.real_077'
$note='D:\yh\qa077_restore.txt'
if($Mode -ne 'xem' -and (Get-Process YomiHub -ea 0)){ throw 'YomiHub dang chay, chua doi ho so' }
if($Mode -eq 'thu'){
  if(Test-Path $real){ throw 'Da o ho so thu' }
  if(-not (Test-Path $qa)){ throw 'Khong co ho so thu' }
  'Documents\YomiHub.real_077 = du lieu that cua chu du an. Thu xong: YomiHub -> YomiHub-QA074, YomiHub.real_077 -> YomiHub (win_profile_077.ps1 -Mode tra)' | Out-File $note -Encoding utf8
  Rename-Item $live 'YomiHub.real_077' -ErrorAction Stop
  try { Rename-Item $qa 'YomiHub' -ErrorAction Stop } catch { Rename-Item $real 'YomiHub'; throw }
}
if($Mode -eq 'tra'){
  if(-not (Test-Path $real)){ throw 'Khong o ho so thu' }
  if(Test-Path $qa){ throw 'Ten ho so thu dang bi chiem' }
  Rename-Item $live 'YomiHub-QA074' -ErrorAction Stop
  Rename-Item $real 'YomiHub' -ErrorAction Stop
  'Da tra lai du lieu that.' | Out-File $note -Encoding utf8
}
Get-ChildItem $d -Directory -Filter 'YomiHub*' | Select-Object Name,LastWriteTime
