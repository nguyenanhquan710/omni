*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
Test Setup         Kiểm tra bảng giá đã được tạo     AutoPricebook

*** Variables ***
${ma_sku_tiki}       AUTOinventoryCaseTiki
${ten_sp_kv}         AUTOinventoryCaseTiki
${ma_sp_kv}          AUTOinventoryCaseTiki

*** Test Cases ***
[Tiki] Đồng bộ giá bán trên Tiki theo bảng giá chung
    [Tags]   KOL-1632    tiki    smoke    live      dev   api    price  system
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv}           ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}

[Tiki] Thay đổi bảng giá đồng bộ trên tiki
    [Tags]   KOL-7694   tiki    system    live      dev   api    price
    Lấy id bảng giá                                         AutoPricebook
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook         5000            ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                 ${pricebook_id}       ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Thêm hàng hóa vào bảng giá thiết lập
    [Tags]   KOL-7695   tiki    system    live      dev   api    price
    Lấy id bảng giá                                         AutoPricebook
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                      ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook         5000            ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                 ${pricebook_id}       ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Xóa hàng hóa khỏi bảng giá thiết lập
    [Tags]   KOL-7696   tiki    system    live      dev   api    price
    Lấy id bảng giá                                         AutoPricebook
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Xóa hàng hóa khỏi bảng giá qua API                      ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Kiểm tra hàng hóa đã đồng bộ                            ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook         20000           ${pricebook_id}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn         ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Kiểm tra đồng bộ giá bán khi liên kết hàng hóa
    [Tags]   KOL-10290   tiki    system    live      dev   api    price
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                      Tiki
    Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa          ${id_sp_tiki}      ${ma_sp_kv}

[Tiki] Kiểm tra đồng bộ giá bán khi thay đổi bảng giá đồng bộ
    [Tags]   KOL-10291   tiki    system    live      dev   api    price
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki
    Lấy id bảng giá                                         AutoPricebook
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}     ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Thay đổi giá bán theo VND trong bảng giá qua API        AutoPricebook         5000            ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                 ${pricebook_id}       ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Kiểm tra đồng bộ giá bán khi import hàng hóa
#    [Tags]   KOL-10292   tiki    system    live      dev   api    price

[Tiki] Kiểm tra đồng bộ giá khi ngừng hoạt động bảng giá
    [Tags]   KOL-10293   tiki    system    live      dev   api    price
    Kiểm tra bảng giá đã được tạo                           tiki
    Lấy id bảng giá                                         tiki
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Ngừng hoạt động bảng giá                                tiki
    Kiểm tra hàng hóa đã đồng bộ                            ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn         ${id_sp_tiki}
    [Teardown]   run keyword   Active hoạt động bảng giá     tiki

[Tiki] Kiểm tra đồng bộ giá khi update giá tại "Thiết lập giá"
    [Tags]   KOL-10294   tiki    system    live      dev   api    price
    Kiểm tra bảng giá đã được tạo                           AutoPricebook
    Lấy id bảng giá                                         AutoPricebook
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Thay đổi giá bán của hàng hóa trong bảng giá            AutoPricebook         ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Kiểm tra đồng bộ giá khi tắt tính năng đồng bộ giá
    [Tags]   KOL-10295   tiki    system    live      dev   api    price
    Lấy id bảng giá                                         AutoPricebook
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Thay đổi giá bán của hàng hóa trong bảng giá            AutoPricebook         ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    Lấy thông tin cấu hình thiết lập                        tiki
    Tắt đồng bộ giá                                         tiki
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn         ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Kiểm tra đồng bộ giá bán khi bảng giá bị xóa
    [Tags]   KOL-10296   tiki    system    live      dev   api    price
    Kiểm tra bảng giá đã được tạo                           tiki
    Lấy id bảng giá                                         tiki
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API                  ${pricebook_id}       ${id_sp_KV}      ${ma_sp_kv}
    Mapping hàng hóa trên sàn                               ${ma_sku_tiki}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki                  ${pricebook_id}
    Xóa bảng giá qua API                                    tiki
    Kiểm tra hàng hóa đã đồng bộ                            ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra giá của hàng hóa không đồng bộ lên sàn         ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

[Tiki] Đồng bộ giá bán bằng cách update hàng hóa tại danh mục hàng hóa
    [Tags]   KOL-10297   tiki    system    live      dev   api    price
    Lấy id bảng giá                                         AutoPricebook
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}          ${ma_sku_tiki}
    Lấy id hàng hóa trên KV                                 ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki
    Lấy thông tin cấu hình thiết lập                        tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                      Tiki
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${id_sp_tiki}
    [Teardown]    Run keywords                              Lấy thông tin cấu hình thiết lập      tiki
    ...           AND                                       Bật đồng bộ giá                       tiki     bang_gia=0

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiki
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_tiki}      ${ma_sp_kv}
    run keyword and ignore error                   wait until keyword succeeds    2x    5s      Xóa mapping HH Tiki bằng sản phẩm trên sàn         ${tiki_shop}    ${ma_sku_tiki}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki                  ${ma_sku_tiki}          ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Lấy item id của sản phẩm trên tiki
    [Arguments]    ${tiki_shop}   ${ma_sku_tiki}
    ${id_sp_tiki}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sku_tiki}
    set test variable    ${id_sp_tiki}      ${id_sp_tiki}

Kiểm tra đồng bộ giá trên Tiki thông qua API
    [Arguments]    ${item_id}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Tiki      ${item_id}

Kiểm tra đồng bộ giá trên Tiki
    [Arguments]     ${item_id}
    ${response}     Get item information via tiki api     ${item_id}
    should be equal as numbers     ${response.json()['price']}  ${gia_moi}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki                        ${tiki_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    wait until keyword succeeds    10x   25S         should contain            ${resp.text}         KvProductSku":"${ma_hh_kv}"

Lấy giá của hàng hóa trên sàn tmdt
    [Arguments]     ${id_hang_hoa}
    ${response}     Get item information via tiki api     ${id_hang_hoa}
    set test variable    ${gia_cu}     ${response.json()['price']}

Kiểm tra giá của hàng hóa không đồng bộ lên sàn
    [Arguments]    ${id_hang_hoa}
    sleep    40s
    ${response}     Get item information via tiki api     ${id_hang_hoa}
    should be equal      ${gia_cu}     ${response.json()['price']}

Kiểm tra đồng bộ giá khi vừa liên kết hàng hóa
    [Arguments]    ${id_sp_tiki}      ${ma_sp_kv}
    Lấy giá của hàng hóa trên sàn tmdt                      ${id_sp_tiki}
    Lấy giá hàng hóa trên KV                                ${ma_sp_kv}
    should be equal as numbers        ${gia_cu}             ${gia_sp_kv}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}       Kiểm tra hàng hóa mapping đã đồng bộ giá   ${ma_sp_kv}

Kiểm tra hàng hóa mapping đã đồng bộ giá
    [Arguments]    ${ma_sp_kv}
    ${product_info}     Get list product infor thr API          ${ma_sp_kv}
    ${response}         Get item information via tiki api       ${id_sp_tiki}
    should be equal as numbers   ${response.json()['price']}    ${product_info[3]}

Thay đổi giá bán của hàng hóa trong bảng giá
    [Arguments]    ${ten_bang_gia}    ${ma_sp}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    wait until keyword succeeds    3x    1s   Changing price in price book thr API    ${ten_bang_gia}    ${ma_sp}    ${gia_moi}