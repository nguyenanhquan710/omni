*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    maping_hh_kw.robot

Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv}           TIKTOKMAP
${ma_sp_kv1}          TIKTOKNOMAP
${ten_sp_kv}          AUTO mapping TIKTOK
${ten_nhom}           auto_test

*** Test Cases ***
[Tiktok] Kiểm tra mapping 1-n khi bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU bằng cách thêm mới hàng hóa kv tại DMHH có mã trùng với 1 sku chưa có liên kết nào
    [Documentation]   Thêm mới hàng hóa A ở KV trùng SKU SP B0, B1, B2 trên sàn tiktok  => TỰ ĐỘNG LIÊN KẾT SP B0, B1, B2 TRÊN SÀN VỚI SP A TRÊN KV
    ...      EXCEPT     Kiểm tra đồng bộ tồn        Kiểm tra đồng bộ giá        Kiểm tra lstt
    [Tags]      KOL-11132    tiktok    smoke   live    dev       api     mapping
    [Setup]     run keyword and ignore error                        delete product thr api              11132tiktokMAP
    lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11132tiktokMAP          11132tiktokMAP     11132titok maping hh 1 - N khi thêm hh
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok          auto_mapping_product=${True}
    Tạo hàng hoá KV trên trang Danh mục qua API                     ${ma_hh_kv}     ${ten_hh_kv}        ${ten_nhom}         10000      5000      100
    Check liên kết 1 - N giữa SP sàn và KV                          ${ma_hh_kv}     ${ten_hh_san_0}     ${ten_hh_san_1}     ${ten_hh_san_2}
    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa      ${ma_hh_kv}         "ProductName":"${ten_hh_san_1}"    "ProductName":"${ten_hh_san_2}"     "ProductName":"${ten_hh_san_0}"
    # Kiểm tra đồng bộ tồn 7. Kiểm tra đồng bộ giá8. Kiểm tra lstt


[Tiktok] Kiểm tra case thêm nhiều liên kết
    [Documentation]  1. Tại DMHH: Chọn mã hàng A     2. Chọn tab Liên kết kênh bán     3. Mở popup "Liên kết hàng lên sàn"
    ...    4. Click icon "+"     5. Chọn 1 hàng B để thêm liên kết (ĐÃ LIÊN KẾT VỚI 3 HH KV rồi)     6. Kiểm tra liên kết tại DMHH    7. Kiểm tra liên kết tại Thiết lập cửa hàng
    ...    8. Kiểm tra đồng bộ tồn9. Kiểm tra LSTT
    ...    EXPECT: Thêm liên kết thành công    + lưu lại log thêm mới liên kết + lưu lại log đồng bộ tồn của 4 sản phẩm
    [Tags]     KOL-11160    tiktok    smoke   live    dev       api     mapping
    [Setup]     run keyword and ignore error                        delete product thr api              11132tiktokMAP
    Tạo biến hàng hóa cho sp trùng sku và sp KV                  11132tiktokMAP       11132tiktokMAP     11132titok maping hh 1 - N khi thêm hh
    Kiểm tra hàng hóa KV đã được tạo

    
#    [Tags]      KOL-11160    tiktok    smoke   live    dev       api     mapping
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn     tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa liên kết mapping hàng hóa
    [Arguments]    ${ma_sp_kv}
    run keyword and ignore error         Delete product mapping Tiktok thr API         ${tiktok_shop}     ${ma_sp_kv}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]     ${ma_sp_kv}
    ${ma_sku_tiktok}    Get item sku tiktok by kv product sku     ${tiktok_shop}        ${ma_sp_kv}
    should be equal as strings    ${ma_sku_tiktok}     ${ma_sp_kv}

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ     ${ma_sp_kv}