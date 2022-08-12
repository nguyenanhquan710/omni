*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../../API/api_shopee.robot
Resource           ../../../../../Common/Lib/common_keywords.robot

*** Keywords ***
Xóa liên kết 1 hàng hóa của kiotviet với tất cả hàng hóa trên sàn
    [Arguments]    ${ten_hang_hoa_kv}
    Tìm kiếm hàng hóa trên kiotviet                                         ${ten_hang_hoa_kv}
    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa đầu tiên trên shopee với hàng hóa trên kiotviet
    [Arguments]    ${hang_shopee}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_shopee}
    ${ten_hang_hoa}     Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}      Lấy id hàng hóa đầu tiên
    set test variable    ${ten_hang_hoa}   ${ten_hang_hoa}
    set test variable    ${id_hang_hoa}   ${id_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Liên kết hàng hóa thứ 2 trên shopee với hàng hóa trên kiotviet
    [Arguments]    ${hang_shopee}   ${hang_kv}
    Tìm kiếm hàng hóa trên sàn  ${hang_shopee}
    ${ten_hang_hoa}     Lấy tên hàng hóa đầu tiên
    ${id_hang_hoa}      Lấy id hàng hóa đầu tiên
    set test variable    ${ten_hang_hoa_2}   ${ten_hang_hoa}
    set test variable    ${id_hang_hoa_2}   ${id_hang_hoa}
    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_hoa_2}     ${hang_kv}
    Đóng menu danh sách hàng liên kết

Thay đổi giá trị tồn kho
    ${so_luong}  Lấy giá trị tồn kho
    ${so_luong}    Evaluate    ${so_luong}+1
    set test variable   ${so_luong}     ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Thay đổi giá bán tăng
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}+1000
    set test variable    ${gia_ban_tang}     ${gia_ban}
    Nhập giá bán    ${gia_ban_tang}
    Lưu thay đổi hàng hóa

Thay đổi giá bán giảm
    ${gia_ban}  Lấy giá bán
    ${gia_ban}  replace string    ${gia_ban}    ,   ${EMPTY}
    ${gia_ban}    Evaluate    ${gia_ban}-1
    set test variable    ${gia_ban_giam}     ${gia_ban}
    Nhập giá bán    ${gia_ban_giam}
    Lưu thay đổi hàng hóa

Tính giá trị tồn kho không bao gồm hàng đẵ đặt
    [Arguments]    ${hang_kv}
    ${so_luong_KH_dat}  Lấy giá trị hàng hóa KH đặt     ${hang_kv}
    ${so_luong}   Evaluate    ${so_luong}-${so_luong_KH_dat}
    run keyword if    ${so_luong}<0   evaluate    ${so_luong}   0
    set test variable   ${so_luong}     ${so_luong}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee

Kiểm tra đồng bộ tồn kho trên Shopee
    ${none}    ${response}    run keyword and ignore error    Get item information via shopee api     ${id_hang_hoa}
    log    ${response.text}
    set test variable   ${response}    ${response}
    should be equal as numbers    ${response.json()['item']['stock']}   ${so_luong}

Kiểm tra đồng bộ tồn kho 1n trên Shopee thông qua API
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho 1n trên Shopee

Kiểm tra đồng bộ tồn kho 1n trên Shopee
    ${none}    ${response}    run keyword and ignore error    Get item information via shopee api     ${id_hang_hoa}
    log    ${response.text}
    ${ton_1}    set variable      ${response.json()['item']['stock']}
    ${none}    ${response}    run keyword and ignore error    Get item information via shopee api     ${id_hang_hoa_2}
    log    ${response.text}
    ${ton_2}    set variable      ${response.json()['item']['stock']}
    ${tong_ton}     evaluate      ${ton_1} + ${ton_2}
    should be equal as numbers    ${tong_ton}    ${so_luong}

Kiểm tra đồng bộ giá trên Shopee thông qua API
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_ban_tang}

Thay đổi giá bán thay đổi theo VND
    Mở tab thiết lập nâng cao
    ${thay_doi}     generate random string      5   [NUMBERS]
    Thiết lập giá bán tăng theo bảng giá        Giá vốn     ${thay_doi}
    Lưu thiết lập sửa bảng giá

Lấy giá bán mới
    [Arguments]    ${ten_hang_hoa}
    ${gia_moi}  Lấy giá đồng bộ                 ${ten_hang_hoa}
    ${gia_moi}  replace string                  ${gia_moi}    ,   ${EMPTY}
    set test variable                           ${gia_moi}     ${gia_moi}

Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API
    [Arguments]     ${id_hang_hoa}=${id_hang_hoa}
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá theo thiết lập giá       ${id_hang_hoa}

Kiểm tra đồng bộ giá theo thiết lập giá
    [Arguments]     ${id_hang_hoa}=${id_hang_hoa}
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    log     ${response.json()['item']['price']}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_moi}

Lấy giá của hàng hóa trên sàn tmdt
    [Arguments]     ${id_hang_hoa}=${id_hang_hoa}
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    set test variable    ${gia_cu}     ${response.json()['item']['price']}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    [Arguments]    ${id_hang_hoa}=${id_hang_hoa}
    sleep    40s
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    should be equal      ${gia_cu}     ${response.json()['item']['price']}

Xóa liên kết sàn
    [Arguments]    ${ten_shop}
    run keyword and ignore error    Xóa liên kết gian hàng tmdt             ${ten_shop}