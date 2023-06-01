*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../../Api/import.robot
Resource    ../Dang_Ban_San_Pham/dang_ban_san_pham.robot
Resource    ../../../../../Api/Pos_Online/api_shopee.robot

Test Setup    Login qua API
*** Variables ***
${item_id}
*** Test Cases ***
[Shopee] Check On thiết lập tự động sao chép khi có hàng hóa mới
    [Tags]    KOL-16473    shopee    smoke    dev  api    order     system
    Lấy thông tin cấu hình thiết lập                    shopee
    Bật/Tắt tự động sao chép hàng hóa khi có hàng hóa mới tạo trên sàn     shopee     is_auto_copy_product=${True}
    Đăng bán sản phẩm lên sàn với hàng không có phân loại
    Tìm kiếm hàng hóa trên KV    ${ten_sp}
    [Teardown]     run keyword and ignore error    Xóa hàng hóa trên shopee       ${item_id}

*** Keywords ***
Tìm kiếm hàng hóa trên KV
    [Arguments]     ${ma_hh_kv}
    FOR    ${i}    IN RANGE     10
        ${id_hh}    get product id     ${ma_hh_kv}
        ${check}    run keyword and return status      should not be equal as strings     ${id_hh}    0
        exit for loop if     ${check}
        run keyword if    '${check}'=='False'    sleep    1m
        run keyword if     '${i}'=='9'    FAIL
    END

Kiểm tra và xóa hàng hóa KV trước khi tạo hàng hóa mới
    [Arguments]    ${shopee_shop}    @{list_sku_sp_san}
    FOR    ${i}     IN     @{list_sku_sp_san}
        Lấy thông tin cấu hình thiết lập                    shopee
        Tùy chỉnh đồng bộ mapping hàng hóa                  shopee     auto_mapping_product=${False}
        run keyword and ignore error    delete product thr api         ${i}
        ${resp}      API GET thông tin hàng hóa trên sàn Shopee        ${shopee_shop}     ${i}
        ${check}    run keyword and return status      should contain               ${resp.text}         KvProductSku":""
        run keyword if    '${check}'=='False'     xóa mapping hh shopee bằng sản phẩm trên sàn     ${shopee_shop}  ${list_sku_sp_san}[${i}]
    END

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn             shopee
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Đăng bán sản phẩm lên sàn với hàng không có phân loại
    ${sku_shopee}           generate random string     25     [LETTERS][NUMBERS]
    ${ten_sp}               generate random string     25     [LETTERS][NUMBERS]
    ${description}          generate random string     100    [LETTERS][NUMBERS]
    ${ton}                  generate random string     3      123456789
    ${gia}                  generate random string     6      123456789
    set test variable       ${sku_shopee}       ${sku_shopee}
    set test variable       ${ten_sp}           ${ten_sp}
    set test variable       ${description}      ${description}
    set test variable       ${gia}              ${gia}
    set test variable       ${ton}              ${ton}
    set test variable       ${category_id}      101674
    ${resp}     Đăng bán sản phẩm lên sàn Shopee với hàng không có phân loại    ${sku_shopee}   ${ten_sp}   ${description}  category_id=${category_id}   gia=${gia}  ton=${ton}
    set test variable       ${item_id}          ${resp.json()['channelProducts'][0]['response']['itemId']}
    log to console     ${item_id}
