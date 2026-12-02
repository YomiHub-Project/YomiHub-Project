# Đối chiếu tệp phát hành YomiHub v0.6.3

Đơn vị kích thước trong bảng là byte. Cột số băm chứa kết quả tính trực tiếp từ tệp phát hành trên máy bằng Get-FileHash -Algorithm SHA256.

| Tệp | Byte local | Byte API | SHA-256 local | Khớp SHA256SUMS? | SHA-256 khớp API? |
|---|---:|---:|---|---|---|
| Install-YomiHub.bat | 458 | 458 | f7c707df965d263208b9f89291d0b73b25fb7d9e4954a034d7aabb38261b5698 | Có | Có |
| Install-YomiHub.ps1 | 1147 | 1147 | c67098ee9227d2e344782527f0a43009bbf410f1c3100eaf9a99c6fc9c7df4bf | Có | Có |
| SHA256SUMS-0.6.3.txt | 1655 | 1655 | a486112a31e0df928abc527a4aa4560917f94f47dd2be0dfe55686521fb04de3 | Không có mục trong danh sách | Có |
| YomiHub-0.6.3-android6-arm64-v8a.apk | 191611680 | 191611680 | 64eb4f0033ab94eb7113c9b08b8c68f44dfaebfc152c87f4e6472dde3371d2ae | Có | Có |
| YomiHub-0.6.3-android6-armeabi-v7a.apk | 180074434 | 180074434 | 17ac0665af691a2c171ce472729ea7fb58297f19c2c9f92899651fe74ec93d00 | Có | Có |
| YomiHub-0.6.3-android6-x86_64.apk | 202356868 | 202356868 | bb5faac29c74f76881b5e1094390c271e2edabb4948954492db17001a9535114 | Có | Có |
| YomiHub-0.6.3-arm64-v8a.apk | 182386089 | 182386089 | cd5e57c32fff1723dd8c5882085ff76edec32a7618e8db9582cc5c70919a338f | Có | Có |
| YomiHub-0.6.3-armeabi-v7a.apk | 179423767 | 179423767 | c8332cb6e64d1523f6c04bce5f7fa09c4a5e09007aa7e8f69e84583709ebbb6d | Có | Có |
| YomiHub-0.6.3-changelog.md | 24226 | 24226 | 1e94562729cc473df3cc87ff5d38fa5f0cfa0b757fe4811d8aa8d9d15015b0b1 | Có | Có |
| YomiHub-0.6.3-windows-x64-full.zip | 265404743 | 265404743 | 8581c315347c9af3ad9d05fd393689b1fe6230c56d08a7016c6bd1f7223bc785 | Có | Có |
| YomiHub-0.6.3-windows-x64-Setup.exe | 131392512 | 131392512 | a6301194dbf1c31c661c007c8236043023508a280cda818c50fd2884464558f2 | Có | Có |
| YomiHub-0.6.3-windows-x64.appxbundle | 270313509 | 270313509 | b1b53583f41c690094219cbe9be5544ecb6a0c7ca4b47344159b6f8c2ad5a696 | Có | Có |
| YomiHub-0.6.3-windows-x64.zip | 131316009 | 131316009 | c2095725388702dd70a2e13b27b979b32dd5e4b59e528fb4e43ae31a202f4bf7 | Có | Có |
| YomiHub-0.6.3-x86_64.apk | 192148090 | 192148090 | a32d5374cc6f1832955a29cc2d4414e5fc487d72539af5222ce066cfe125bbb7 | Có | Có |
| YomiHub-RootCA.cer | 822 | 822 | a9bb1c0d81675c183481ea35fac290cbc907b62154d27d63a323396db8019950 | Có | Có |
| YumiHub-Android-TV-0.6.3-arm64-v8a.apk | 182014685 | 182014685 | c874cb360fa9fbfe31c1e556ca9a615f287f2a256cfe03a1f7aa4ef778cb4017 | Có | Có |
| YumiHub-Android-TV-0.6.3-armeabi-v7a.apk | 179026759 | 179026759 | fc9bdb4c5e6fac3c7ea2bc7e17c87c79a5dffe23e52cd2533510fb0891b2efa3 | Có | Có |
| YumiHub-Android-TV-0.6.3-x86_64.apk | 191786814 | 191786814 | d07e2c8b58a94b852d7d57a25264b42f0b2314e7e5c0e17caf1de05620b5e9fa | Có | Có |

ĐẠT cho 18/18 tệp được yêu cầu. Tên, kích thước và SHA-256 tính trên máy khớp assets[].name, assets[].size và assets[].digest của [GitHub API releases/latest](https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest), tag v0.6.3, release ID 452463312. API trả thêm TECHNICAL_UPDATE_NOTES.md (634.702 byte), ngoài danh sách tải của brief.

Đã đọc metadata bằng GitHub GET releases/latest, lấy số byte local bằng Get-ChildItem -File output/0.6.3 và tính lại từng mã bằng Get-FileHash -Algorithm SHA256. Đối chiếu các mục có tên trong output/0.6.3/SHA256SUMS-0.6.3.txt. Chính tệp danh sách băm và các mục khác vắng trong danh sách được kiểm trực tiếp với digest GitHub.
