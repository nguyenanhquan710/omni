*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_sendo_dong_bo_gia}     1481_46722643
${ma_sp_kv_dong_bo_gia}         AUTOTLGBcaseSendoPrice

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
    [Tags]     KOL-7637    sendo     system    live   dev  api     price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL7637DLTprice      KOL-7637 Xóa hh khỏi bảng giá thiết lập SENDO
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}         ${ma_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                ${pricebook_id}
    API GET thông tin hàng hóa trên sàn Sendo                               ${sku_hh_san}        ${ma_hh_KV}
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}      ${id_sp_KV}    ${ma_hh_KV}
    Kiểm tra hàng hóa đã đồng bộ                                            ${ma_hh_KV}
    Lấy giá của hàng hóa trên sàn tmdt                                      ${item_id}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         20000         ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${item_id}

[Sendo] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]     KOL-7635    sendo     system    live   dev  api     price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL7635ADDprice      KOL-7635 thêm hh vào bảng giá thiết lập SENDO
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Xóa hàng hóa khỏi bảng giá qua API                                      ${pricebook_id}        ${id_sp_KV}    ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                 ${pricebook_id}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}         ${ma_hh_KV}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook          20000      ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}        ${id_sp_KV}    ${ma_hh_KV}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}        ${ma_hh_KV}
    Lấy item id của sản phẩm                                                ${sendo_shop}          ${ma_hh_KV}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

[Sendo] Thay đổi bảng giá đồng bộ trên Sendo
    [Tags]   KOL-7634   sendo    system    live      dev       api    price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL7634CHANGEprice      KOL-7634 hay đổi bảng giá đồng bộ SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}       ${ma_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                  ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_hh_KV}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         5000            ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}       ${ma_hh_KV}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

[Sendo] Đồng bộ giá bán bằng cách update hàng hóa tại danh mục hàng hóa
    [Tags]   KOL-10314   sendo    system    live      dev     api    price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10314priceUD      KOL-10314 update hàng hóa tại danh mục SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}       ${ma_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo
    Lấy thông tin cấu hình thiết lập                                        sendo
    Tùy chỉnh đồng bộ mapping hàng hóa                                      sendo
    Thay đổi giá của sản phẩm                                               ${ma_hh_kv}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

[Sendo] Kiểm tra đồng bộ giá bán khi bảng giá bị xóa
    [Tags]   KOL-10313   sendo    system    live      dev     api    price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10313priceDLT      KOL-10313 update price khi bảng giá bị xóa SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}       ${ma_hh_KV}
    Kiểm tra bảng giá đã được tạo                                           sendo
    Lấy id bảng giá                                                         sendo
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}      ${id_sp_KV}     ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                ${pricebook_id}
    Xóa bảng giá qua API                                                    sendo
    Lấy giá của hàng hóa trên sàn tmdt                                      ${item_id}
    Thay đổi giá của sản phẩm                                               ${ma_hh_KV}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${item_id}

[Sendo] Kiểm tra đồng bộ giá khi tắt tính năng đồng bộ giá
    [Tags]   KOL-10312   sendo    system    live      dev       api    price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10312price01f4      KOL-10312 update price tắt đồng bộ giá SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}       ${ma_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}      ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Tắt đồng bộ giá                                                         sendo
    Lấy giá của hàng hóa trên sàn tmdt                                      ${item_id}
    Thay đổi giá của sản phẩm                                               ${ma_hh_KV}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${item_id}

[Sendo] Kiểm tra đồng bộ giá khi update giá tại "Thiết lập giá"
    [Tags]   KOL-10311   sendo    system    live      dev       api    price
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10311price5881     KOL-10311 update giá tại Thiết lập giá SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}         ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}       ${ma_hh_KV}
    Lấy id bảng giá                                                         AutoPricebook
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}      ${ma_hh_KV}
    Thay đổi giá bán của hàng hóa trong bảng giá                            AutoPricebook         ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                  ${pricebook_id}
    Lấy giá của hàng hóa trên sàn tmdt                                      ${item_id}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

[Sendo] Kiểm tra đồng bộ giá khi ngừng hoạt động bảng giá
    [Tags]   KOL-10310    sendo    system    live      dev       api    price
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10310priceSTOP347     KOL-10310 update ngừng hoạt động bảng giá SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}          ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}        ${ma_hh_KV}
    Kiểm tra bảng giá đã được tạo                                           sendo
    Lấy id bảng giá                                                         sendo
    Lấy item id của sản phẩm                                                ${sendo_shop}        ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}      ${id_sp_KV}     ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                ${pricebook_id}
    Lấy giá của hàng hóa trên sàn tmdt                                      ${item_id}
    Ngừng hoạt động bảng giá                                                sendo
    Thay đổi giá của sản phẩm                                               ${ma_hh_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn                         ${item_id}
    [Teardown]   run keyword   Active hoạt động bảng giá                    sendo

[Sendo] Kiểm tra đồng bộ giá bán khi thay đổi bảng giá đồng bộ
    [Tags]   KOL-10308   sendo    system    live      dev      api    price
    Tạo biến hàng hóa sàn và KV                                             SKU45410         sendoKOL10308pricef7w8r4     KOL-10308 thay đổi bảng giá đồng bộ SENDO
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_KV}          ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                 ${sku_hh_san}        ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo
    Lấy id bảng giá                                                         AutoPricebook
    Lấy item id của sản phẩm                                                ${sendo_shop}         ${ma_hh_KV}
    Lấy id hàng hóa trên KV                                                 ${ma_hh_KV}
    Thêm mới hàng hóa vào bảng giá qua API                                  ${pricebook_id}       ${id_sp_KV}     ${ma_hh_KV}
    Lấy thông tin cấu hình thiết lập                                        sendo
    Bật đồng bộ giá                                                         sendo                 ${pricebook_id}
    Thay đổi giá bán theo VND trong bảng giá qua API                        AutoPricebook         5000            ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                                 ${pricebook_id}       ${ma_hh_KV}
    Kiểm tra đồng bộ giá trên Sendo thông qua API                           ${item_id}

[Sendo] Kiểm tra đồng bộ giá bán khi liên kết hàng hóa
    [Tags]   KOL-10307   sendo    system    live      dev      api    price
    Tạo biến hàng hóa sàn và KV                                                 SKU10030         SKU10030           KOL-10308 thay đổi bảng giá đồng bộ SENDO
    Kiểm tra hàng hóa KV đã được tạo                                            ${ma_hh_KV}          ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                                            sendo
    Bật đồng bộ giá                                                             sendo
    Lấy thông tin cấu hình thiết lập                                            sendo
    Tùy chỉnh đồng bộ mapping hàng hóa                                          sendo              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                ${ma_hh_KV}        ${sku_hh_san}
    Lấy item id của sản phẩm                                                    ${sendo_shop}      ${ma_hh_KV}
    Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa                              ${item_id}         ${ma_hh_KV}

*** Keywords ***
Kiểm tra hàng hóa đã tự động mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa
    [Arguments]    ${item_id}      ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt                      ${item_id}
    Lấy giá hàng hóa trên KV                                ${ma_sp_kv}
    should be equal as numbers        ${gia_cu}             ${gia_sp_kv}

Lấy giá của hàng hóa trên sàn tmdt
    [Arguments]     ${id_hang_hoa}
    ${response}     Get item information via sendo api      ${id_hang_hoa}
    set test variable    ${gia_cu}      ${response.json()['result']['price']}

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Sendo bằng sản phẩm trên sàn       ${sendo_shop}    ${sku_sp_san}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    [Arguments]    ${id_hang_hoa_san}=${id_hang_hoa}
    sleep    30s
    ${response}     Get item information via sendo api         ${id_hang_hoa_san}
    should be equal      ${gia_cu}     ${response.json()['result']['price']}

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Sendo     ${sendo_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]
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

Thay đổi giá bán của hàng hóa trong bảng giá
    [Arguments]    ${ten_bang_gia}    ${ma_sp}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Changing price in price book thr API    ${ten_bang_gia}    ${ma_sp}    ${gia_moi}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ma_hh_KV}
    wait until keyword succeeds    ${retry}x    ${retry_interval}       Kiểm tra hàng hóa mapping đã đồng bộ giá    ${ma_hh_KV}

Kiểm tra hàng hóa mapping đã đồng bộ giá
    [Arguments]    ${ma_hh_KV}
    ${item_id}          Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_hh_KV}
    ${product_info}     Get list product infor thr API          ${ma_hh_KV}
    ${response}         Get item information via sendo api       ${item_id}
    should be equal as numbers   ${response.json()['result']['price']}    ${product_info[3]}