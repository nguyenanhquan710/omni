*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Ban_hang/ban_hang.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Suite Setup            Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
*** Variables ***
${ten_kenh_ban}    Shopee
${ten_shop_1}    kiotviet_test2021
${ten_shop_2}    Platform SANDBOX 3218 240f8e7da4611a92a8f6

*** Test Cases ***
Tạo_đơn_đặt_hàng_trên_KV_giao_diện_live
     [Documentation]
     [Tags]      create_oder_case1
     Đi đến 'Hàng hoa danh mục'
    #{lấy ra 1 sản phẩm trên KV, chưa liên kết với hàng hoá trên sàn}
    ${list_ten_hang_hoa_KV}    ${list_ma_hang_hoa_KV}    Danh sách hàng hoá theo điều kiện trên trang danh mục    Tất cả
    Đi đến trang 'Bán hàng'
    Tạo đơn đặt hàng trên trang bán hàng    ${list_ten_hang_hoa_KV}[2]     3
    ${ma_don_hang}    Lấy mã phiếu đặt hàng trên popup xử lý đặt hàng
    #kiểm tra kết quả đặt hàng
    Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng    ${ma_don_hang}[0]    ${list_ten_hang_hoa_KV}[2]
    [Teardown]     run keyword and ignore error    Xoá đơn hàng đặt hàng trên KV    ${ma_don_hang}[0]

Tạo_hoá_đơn_trên_KV_live
    [Tags]    create_inv_case1
    ${so_luong_hang_hoa}    set variable     3
    Đi đến 'Hàng hoa danh mục'
    #{lấy ra 1 sản phẩm trên KV, chưa liên kết với hàng hoá trên sàn}
    ${list_ten_hang_hoa_KV}    ${list_ma_hang_hoa_KV}    Danh sách hàng hoá theo điều kiện trên trang danh mục    Tất cả
    Đi đến trang 'hoá đơn'
    ${hoa_don_id_old}    Lấy đơn hàng cuối cùng trong danh sách hoá đơn
    Đi đến trang 'Bán hàng'
    Tạo hoá đơn trên trang bán hàng    ${list_ten_hang_hoa_KV}[2]     ${so_luong_hang_hoa}
    Đi đến trang 'hoá đơn'
    Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch hoá đơn    ${hoa_don_id_old}    ${list_ten_hang_hoa_KV}[2]    ${list_ma_hang_hoa_KV}[2]    ${so_luong_hang_hoa}

*** Keywords ***
Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa}
    Đi đến trang 'đặt hàng'
    ${res}    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
    should contains     ${res}    ${ten_hang_hoa}

Lấy đơn hàng cuối cùng trong danh sách hoá đơn
    ${results}    wait element and get text    ${xpath_hoa_don_cuoi_cung}
    ${hoa_don_id}    get regexp matches    ${results}    HD(\\d+)    1
    [Return]    ${hoa_don_id}[0]

Check kết quả tạo đơn hàng vừa đặt tren trang Giao dịch hoá đơn
    [Arguments]    ${hoa_don_id_old}    ${ten_hang_hoa}    ${ma_hang_hoa}    ${so_luong_hang_hoa}
    #đã tạo được hoá đơn mới hơn hoá đơn cũ 1 đơn vị
    ${hoa_don_id_new}    Lấy đơn hàng cuối cùng trong danh sách hoá đơn
    ${hoa_don_id_old}    convert to number    ${hoa_don_id_old}
    ${hoa_don_id_new}    convert to number    ${hoa_don_id_new}
    ${check}   evaluate    ${hoa_don_id_new}-${hoa_don_id_old}
    should be equal as numbers    ${check}    1
    # check nội dung hoá đơn
    wait element and click    ${xpath_hoa_don_cuoi_cung}
    ${res}    wait element and get text     ${table_hoa_don}
    should contains    ${res}    ${ten_hang_hoa}
    ${res2}    wait element and get text    ${table_responsive}
    should contains    ${res2}    Tổng số lượng: ${so_luong_hang_hoa}    Tổng tiền hàng:    Khách cần trả:    Khách đã trả:
