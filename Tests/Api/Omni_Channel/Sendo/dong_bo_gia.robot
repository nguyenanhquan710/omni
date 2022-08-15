*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_sendo_dong_bo_gia}     1481_46722643
${ma_sp_kv_dong_bo_gia}         AUTOTLGBcaseSendo

*** Test Cases ***
[Sendo] Đồng bộ giá bán trên Sendo theo bảng giá chung
    [Tags]   KOL-1629  sendo   smoke   system   live    dev   api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv_dong_bo_gia}         ${ma_sp_kv_dong_bo_gia}
    Lấy thông tin cấu hình thiết lập                        sendo
    Bật đồng bộ giá                                         sendo
    Mapping hàng hóa trên sàn                               ${ma_sku_sendo_dong_bo_gia}  ${ma_sp_kv_dong_bo_gia}
    Lấy item id của sản phẩm                                ${sendo_shop}   ${ma_sp_kv_dong_bo_gia}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv_dong_bo_gia}
    Kiểm tra đồng bộ giá trên Sendo thông qua API

[Sendo] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]     KOL-7637    sendo     system    live   dev   quick   api     price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL7637DLTprice      KOL-7637 Xóa hh khỏi bảng giá thiết lập SENDO
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                ${pricebook_id}
    API GET thông tin hàng hóa trên sàn Sendo                               ${sku_hh_san}        ${ma_hh_KV}
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy thông tin tồn kho của sp trên sàn Sendo                             ${sku_hh_san}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         20000      ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${item_id}

[Sendo] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]     KOL-7635    sendo     system    live   dev   quick   api     price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL7635ADDprice      KOL-7635 thêm hh vào bảng giá thiết lập SENDO
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}        ${id_sp_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                 ${pricebook_id}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}         ${ma_hh_KV}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook          20000      ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}        ${id_sp_KV}
    Get thông tin bảng giá qua API                                          ${pricebook_id}        AUTOPriceSync
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

*** Keywords ***
Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Sendo bằng sản phẩm trên sàn       ${sendo_shop}    ${sku_sp_san}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    [Arguments]    ${id_hang_hoa}=${id_hang_hoa}
    ${retry_1}    evaluate     ${retry}
    FOR    ${i}    IN RANGE     ${retry}
        ${response}     Get item information via sendo api         ${id_hang_hoa}
        ${check}    run keyword and return status      should be equal      ${gia_cu}     ${response.json()['item']['price']}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep      ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL     hàng hóa ${id_hang_hoa} vẫn đồng bộ giá
    END


Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Sendo     ${sendo_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_hh_san}}     ${ten_hh_san}[0]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   Get Sendo channel id thr API    ${sendo_shop}
    set suite variable    ${channel_id}     ${channel_id}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Lấy item id của sản phẩm
    [Arguments]    ${sendo_shop}   ${ma_sp_kv}
    ${item_id}  Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_sp_kv}
    set test variable    ${item_id}     ${item_id}

Kiểm tra đồng bộ giá trên Sendo thông qua API
    [Arguments]     ${item_id}=${item_id}     ${gia}=${gia_moi}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via sendo api     ${item_id}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['price']}  ${gia}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers  ${response.json()['result']['price']}  ${gia}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_sendo}      ${ma_sp_kv}
    Run keyword and ignore error           wait until keyword succeeds    2x    5s      Delete product mapping Sendo thr API            ${sendo_shop}   ${ma_sku_sendo}
    Mapping product with sendo thr API     ${sendo_shop}   ${ma_sku_sendo}  ${ma_sp_kv}