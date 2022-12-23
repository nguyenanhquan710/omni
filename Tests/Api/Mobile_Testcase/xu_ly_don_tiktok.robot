*** Settings ***
Resource            xu_ly_don_tiktok_kw.robot
Test Setup          Set bearer token cho testcase mobile
*** Test Cases ***
[Tiktok] Tab xử lý đơn - Chưa xử lý - Đơn Tiktok(hàng mapping kv) - Xác nhận đơn -Hãng vận chuyển đến lấy hàng - xác nhận
    [Tags]     KOL-15329
    get Channel Id sàn Tiktok

hfhfjfk
    get Channel Id sàn Tiktok     ${tiktok_shop}