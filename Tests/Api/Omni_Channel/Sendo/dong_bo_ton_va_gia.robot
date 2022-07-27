*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_sendo_dong_bo_gia}     1481_46722643
${ma_sp_kv_dong_bo_gia}         AUTOTLGBcaseSendo

*** Test Cases ***
[Sendo] Đồng bộ giá bán trên Sendo
    [Tags]   KOL-1629  sendo   smoke   system   live    dev   api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv_dong_bo_gia}         ${ma_sp_kv_dong_bo_gia}
    Lấy thông tin cấu hình thiết lập                        sendo
    Bật đồng bộ giá                                         sendo
    Mapping hàng hóa trên sàn                               ${ma_sku_sendo_dong_bo_gia}  ${ma_sp_kv_dong_bo_gia}
    Lấy item id của sản phẩm                                ${sendo_shop}   ${ma_sp_kv_dong_bo_gia}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv_dong_bo_gia}
    Kiểm tra đồng bộ giá trên Sendo thông qua API

[Sendo] Đồng bộ tồn kho trên Sendo
    [Tags]   KOL-1628  sendo   quick  system  smoke   live   api    inventory
    Lấy thông tin cấu hình thiết lập            sendo
    Bật đồng bộ tồn                             sendo
    Mapping hàng hóa trên sàn                               ${ma_sku_sendo_dong_bo_gia}  ${ma_sp_kv_dong_bo_gia}
    Lấy item id của sản phẩm                    ${sendo_shop}   ${ma_sp_kv_dong_bo_gia}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv_dong_bo_gia}
    Kiểm tra đồng bộ tồn kho trên Sendo thông qua API

[Sendo] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10317  sendo   quick  system  smoke   live   api    inventory
   Lấy thông tin cấu hình thiết lập            sendo
   Bật đồng bộ tồn                             sendo     2
   Mapping hàng hóa trên sàn                               ${ma_sku_sendo_dong_bo_gia}  ${ma_sp_kv_dong_bo_gia}
   Lấy item id của sản phẩm                    ${sendo_shop}   ${ma_sp_kv_dong_bo_gia}
   Lấy thông tin tồn kho hh KV                 ${ma_sp_kv_dong_bo_gia}
   Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv_dong_bo_gia}
   Kiểm tra đồng bộ tồn kho trên Sendo theo công thức tồn kho trừ đặt hàng


*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   Get Sendo channel id thr API    ${sendo_shop}
    set suite variable    ${channel_id}     ${channel_id}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   [NUMBERS]
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${sendo_shop}   ${ma_sp_kv}
    ${item_id}  Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_sp_kv}
    set test variable    ${item_id}     ${item_id}

Kiểm tra đồng bộ giá trên Sendo thông qua API
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via sendo api     ${item_id}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['price']}  ${gia_moi}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers  ${response.json()['result']['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Sendo thông qua API
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via Sendo api     ${item_id}
        log    ${response.json()}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['stock_quantity']}   ${ton_moi}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers    ${response.json()['result']['stock_quantity']}   ${ton_moi}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_sendo}      ${ma_sp_kv}
    Run keyword and ignore error           wait until keyword succeeds    2x    5s      Delete product mapping Sendo thr API            ${sendo_shop}   ${ma_sku_sendo}
    Mapping product with sendo thr API     ${sendo_shop}   ${ma_sku_sendo}  ${ma_sp_kv}

Kiểm tra đồng bộ tồn kho trên Sendo theo công thức tồn kho trừ đặt hàng
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${item_id}  Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_sp_kv_dong_bo_gia}
    ${response}     Get item information via sendo api     ${item_id}
    log    ${response.json()['result']['stock_quantity']}
    should be equal as numbers         ${response.json()['result']['stock_quantity']}     ${ton_tru_dat}