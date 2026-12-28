# Tạo khóa ký Android của Trong Veo MỘT LẦN trên máy anh Sơn. Mất khóa là không cập nhật được cho người đang dùng.
# Khóa nằm ngoài thư mục mã nguồn để không bị đưa nhầm lên GitHub.
$ErrorActionPreference = "Continue"
$K = Join-Path $env:USERPROFILE "TrongVeo-Khoa-Ky"; $jks = Join-Path $K "trongveo.jks"; $jksTam = Join-Path $K "dang-tao.jks"; $tepMk = Join-Path $K "TV_KEYSTORE_PASS.txt"; $tepB64 = Join-Path $K "TV_KEYSTORE_B64.txt"; $tepVt = Join-Path $K "chung-thu.txt"
$kho = "https://github.com/future-edu-vn/trongveo"
function Dung($s) { Write-Host $s -ForegroundColor Red; exit 1 }

$noi = @("$env:JAVA_HOME\bin\keytool.exe", "$env:USERPROFILE\Documents\cleanyourtv-vhga\toolchain\jdk-*\bin\keytool.exe", "$env:ProgramFiles\Java\*\bin\keytool.exe", "$env:ProgramFiles\Eclipse Adoptium\*\bin\keytool.exe", "$env:ProgramFiles\Microsoft\jdk-*\bin\keytool.exe", "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe")
$kt = Get-ChildItem $noi -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $kt) { $kt = (Get-Command keytool -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
if (-not $kt) { Dung "Không thấy keytool. Hãy cài Java 17 trở lên tại https://adoptium.net rồi chạy lại tệp này." }

# Lần trước đóng cửa sổ giữa chừng: đủ khóa và mật khẩu thì dùng tiếp
if (-not (Test-Path $jks) -and (Test-Path $jksTam) -and (Test-Path $tepMk)) { Move-Item $jksTam $jks }
if (Test-Path $jks) {
  Write-Host "Đã có khóa, không tạo lại. Dưới đây là vân tay của khóa đang có." -ForegroundColor Yellow
  if (-not (Test-Path $tepMk)) { Dung "Có khóa nhưng thiếu TV_KEYSTORE_PASS.txt. Hãy lấy lại tệp này từ bản sao lưu." }
  $pw = [IO.File]::ReadAllText($tepMk).Trim()
} else {
  if (Test-Path $tepMk) { Dung "Thư mục $K còn tệp mật khẩu nhưng không có khóa. Hãy lấy lại trongveo.jks từ bản sao lưu, đừng tạo khóa mới." }
  New-Item -ItemType Directory -Force -Path $K | Out-Null
  $b = New-Object byte[] 24; $r = [Security.Cryptography.RandomNumberGenerator]::Create(); $r.GetBytes($b); $r.Dispose()
  $pw = -join ($b | ForEach-Object { $_.ToString("x2") })
  if (Test-Path $jksTam) { Remove-Item $jksTam }
}
$env:TV_KS_PASS = $pw   # keytool đọc mật khẩu từ biến môi trường, không hiện trong danh sách tiến trình
if (-not (Test-Path $jks)) {
  & $kt -genkeypair -keystore "$jksTam" -storetype PKCS12 -alias trongveo -keyalg RSA -keysize 4096 -validity 10950 '-storepass:env' TV_KS_PASS -dname "CN=Trong Veo"
  if (-not (Test-Path $jksTam)) { Dung "Chưa tạo được khóa. Chụp màn hình này gửi lại để kiểm tra." }
  [IO.File]::WriteAllText($tepMk, $pw)
  if (-not (Test-Path $tepMk) -or [IO.File]::ReadAllText($tepMk) -ne $pw) { Dung "Chưa ghi được tệp mật khẩu nên chưa dùng khóa này. Kiểm lại ổ đĩa rồi chạy lại." }
  Move-Item $jksTam $jks
}
$cc = Join-Path $K "tam.cer"
& $kt -exportcert -keystore "$jks" -alias trongveo '-storepass:env' TV_KS_PASS -file "$cc" 2>$null
$env:TV_KS_PASS = $null
if (-not (Test-Path $cc)) { Dung "Không đọc được khóa. Kiểm lại tệp TV_KEYSTORE_PASS.txt." }
$sha = [Security.Cryptography.SHA256]::Create(); $vt = -join ($sha.ComputeHash([IO.File]::ReadAllBytes($cc)) | ForEach-Object { $_.ToString("x2") }); Remove-Item $cc
[IO.File]::WriteAllText($tepB64, [Convert]::ToBase64String([IO.File]::ReadAllBytes($jks)))
[IO.File]::WriteAllText($tepVt, $vt + "`n")

Write-Host ""
Write-Host "XONG. Khóa nằm ở: $K" -ForegroundColor Green
Write-Host "Vân tay SHA-256 (công khai được): $vt" -ForegroundColor Green
Write-Host ""
Write-Host "Việc tiếp theo:"
Write-Host "1. Chép cả thư mục trên ra hai nơi, ví dụ USB và ổ cứng rời. KHÔNG gửi cho ai, KHÔNG dán vào chat."
Write-Host "2. Mở $kho/settings/environments, tạo môi trường tên: phat-hanh"
Write-Host "   Ở Deployment branches and tags chọn Selected branches and tags, thêm: main"
Write-Host "3. Trong môi trường đó, bấm Add environment secret hai lần:"
Write-Host "   TV_KEYSTORE_B64  = toàn bộ nội dung tệp TV_KEYSTORE_B64.txt"
Write-Host "   TV_KEYSTORE_PASS = nội dung tệp TV_KEYSTORE_PASS.txt"
Write-Host "4. Trang GitHub vừa mở đã điền sẵn chung-thu.txt (chỉ có vân tay). Bấm Commit changes, chọn nhánh main."
if (-not $env:TV_KHONG_MO) {
  Start-Process explorer.exe $K
  Start-Process "$kho/new/main?filename=chung-thu.txt&value=$vt"
}
