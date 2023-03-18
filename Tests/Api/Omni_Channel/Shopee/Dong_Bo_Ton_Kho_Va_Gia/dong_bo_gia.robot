*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
#Resource    ../../../../Omni_Channel/Shopee/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia_kw.robot
Suite Setup        Login qua API
Test Setup         Kiểm tra bảng giá đã được tạo     AutoPricebook

*** Variables ***
${id_bang_gia_chung}            0
${ma_sp_kv}                 ab111
${sp_shopee_1}              AUTOPriceSync1
${sp_shopee_2}              AUTOPriceSync2

*** Test Cases ***
[Shopee] Đồng bộ giá bán trên shopee theo bảng giá chung
    [Tags]    KOL-1624  shopee   smoke   system   live    dev  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                           shopee
    Bật đồng bộ giá                                                            shopee
    Mapping hàng hóa trên sàn                                                  ${sp_shopee_1}     ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                       ${sp_shopee_1}     id_hang_hoa
    Thay đổi giá của sản phẩm                                                  ${ma_sp_kv}
    Get id hàng hóa trên shopee                                                ${sp_shopee_1}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API          ${id_sp_shopee}

[Shopee] Thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn rồi mở đồng bộ giá bán
    [Tags]    KOL-7708    shopee     system    live   dev  api     price
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}       ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}       id_hang_hoa
    Mapping hàng hóa trên sàn                                               ${sp_shopee_2}       ${ma_sp_kv}
    Lấy id bảng giá                                                         AutoPricebook
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook        5000            ${pricebook_id}
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}      ${id_sp_KV}     ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}      ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee               ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}      ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7707    shopee     system    live   dev  api     price
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv}        ${ma_sp_kv}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                ${pricebook_id}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}        id_hang_hoa
    Mapping hàng hóa trên sàn                                               ${sp_shopee_2}        ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
    Kiểm tra hàng hóa đã đồng bộ                                            AutoPricebook         ${ma_sp_kv}     ${sp_shopee_1}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy giá của hàng hóa đồng bộ theo bảng giá chung                        ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         20000           ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${id_sp_shopee}
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

[Shopee] Mở đồng bộ giá bán sau đó thêm hàng hóa vào bảng giá thiết lập với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7706    shopee     system    live   dev  api     price
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                ${pricebook_id}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}        id_hang_hoa
    Mapping hàng hóa trên sàn                                               ${sp_shopee_2}        ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         10000           ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}       ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       ${id_sp_shopee}
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

[Shopee] Đồng bộ giá bán trên shopee với hàng hóa có liên kết với nhiều hàng hóa trên sàn
    [Tags]    KOL-7705    shopee     system    live   dev  api     price
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                ${id_bang_gia_chung}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}        id_hang_hoa
    Mapping hàng hóa trên sàn                                               ${sp_shopee_2}        ${ma_sp_kv}
    Thay đổi giá của sản phẩm                                               ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       ${id_sp_shopee}

[Shopee] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]    KOL-7704    shopee     system    live   dev  api     price
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                ${pricebook_id}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}        id_hang_hoa
    Kiểm tra hàng hóa đã đồng bộ                                            AutoPricebook         ${ma_sp_kv}       ${sp_shopee_1}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}       ${ma_sp_kv}
    Lấy giá của hàng hóa đồng bộ theo bảng giá chung                        ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         20000      ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${id_sp_shopee}
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

[Shopee] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]    KOL-7703    shopee     system    live   dev  api     price
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}        ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                 ${pricebook_id}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}         ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}         id_hang_hoa
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook          20000      ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}        ${id_sp_KV}     ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}       ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       ${id_sp_shopee}
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

[Shopee] Thay đổi bảng giá đồng bộ trên shopee
    [Tags]    KOL-7702    shopee     system    live   dev  api     price
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                        shopee
    Bật đồng bộ giá                                                         shopee                ${pricebook_id}
    Mapping hàng hóa trên sàn                                               ${sp_shopee_1}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên shopee                                    ${sp_shopee_1}        id_hang_hoa
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         20000      ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}       ${ma_sp_kv}
    Get id hàng hóa trên shopee                                             ${sp_shopee_1}
#    Kiểm tra Lịch sử đồng bộ                                                Kiểm tra nội dung đồng bộ trên lịch sử thao tác thành công
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API       ${id_sp_shopee}
    [Teardown]     Bật đồng bộ giá        shopee    bang_gia=0

*** Keywords ***
Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    shopee
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${sku_sp_san}      ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     run keyword and ignore error     Xóa mapping HH Shopee bằng sản phẩm trên sàn      ${shopee_shop}    ${sku_sp_san}
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee      ${sku_sp_san}    ${ma_hh_KV}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Kiểm tra đồng bộ giá trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    [Arguments]     ${item_id}=${ma_sku_shopee}
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${item_id}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers   ${response.json()['response']['item_list'][0]['price_info'][0]['current_price']}  ${gia_moi}

Get id hàng hóa trên shopee
    [Documentation]    get ID hàng hóa trên sàn shopee bằng mã SKU sản phẩm qua API
    [Arguments]     ${sku_sp_san}
    ${res}     api_shopee.api get thông tin hàng hóa trên sàn shopee    ${shopee_shop}     ${sku_sp_san}
    ${get_item_id}      get value from json    ${res.json()}    $.Data..ItemId
    ${id_sp_shopee}     set variable    ${get_item_id}[0]
    set test variable   ${id_sp_shopee}     ${id_sp_shopee}
    [Return]    ${id_sp_shopee}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra nội dung đồng bộ trên lịch sử thao tác
    [Arguments]    @{noi_dung}
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Kiểm tra nội dung lịch sử thao tác     @{noi_dung}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if          '${i}'=='3'    FAIL     ${TEST_TAGS} Lịch sử thao tác không có nội dung ${noi_dung}
    END

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}
    wait until keyword succeeds    ${retry}x    ${retry_interval}       Kiểm tra hàng hóa mapping đã đồng bộ giá   ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}

Kiểm tra hàng hóa mapping đã đồng bộ giá
    [Arguments]    ${ten_bang_gia}      ${ma_sp_kv}      ${ma_sku_sp_san}
    ${item_id}          Get id hàng hóa trên shopee             ${ma_sku_sp_san}
    ${giaban}           Get price of product in price book thr API          ${ten_bang_gia}    ${ma_sp_kv}
    ${response}         Get item information via shopee api     ${item_id}
    should be equal as numbers   ${response.json()['response']['item_list'][0]['price_info'][0]['current_price']}  ${giaban}

Lấy giá của hàng hóa đồng bộ theo bảng giá chung
    [Arguments]    ${ma_sp_kv}
    ${product_info}     Get list product infor thr API          ${ma_sp_kv}
    set test variable    ${gia_cu}     ${product_info[3]}

Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API
    [Arguments]     ${id_hang_hoa}=${id_hang_hoa}
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá theo thiết lập giá       ${id_hang_hoa}

Kiểm tra đồng bộ giá theo thiết lập giá
    [Arguments]     ${id_hang_hoa}=${id_hang_hoa}
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    should be equal as numbers   ${response.json()['response']['item_list'][0]['price_info'][0]['current_price']}  ${gia_moi}

Lấy item id của sản phẩm trên shopee
    [Arguments]       ${ma_sku_san}  ${ten_bien}=test_variable  ${shopee_shop}=shopee
    ${item_id}        Get id hàng hóa trên shopee  ${ma_sku_san}
    set test variable    ${${ten_bien}}      ${item_id}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    [Arguments]    ${id_hang_hoa}=${id_hang_hoa}
    sleep    40s
    ${response}     Get item information via shopee api     ${id_hang_hoa}
    should be equal      ${gia_cu}     ${response.json()['response']['item_list'][0]['price_info'][0]['current_price']}