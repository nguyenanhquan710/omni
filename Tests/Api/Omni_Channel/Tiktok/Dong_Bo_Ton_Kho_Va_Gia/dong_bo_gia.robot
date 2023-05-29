*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Api/api_danhmuc_hanghoa.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup           Login qua API
*** Variables ***
${id_bang_gia_chung}            0
${ma_sp_kv}           AUTOpriceCaseTIKTOK
${ten_sp_kv}          AUTOpriceCaseTIKTOK
${ma_Sku_sp_san}      AUTOpriceCase

*** Test Cases ***
[Tiktok] Kiểm tra đồng bộ giá bán khi liên kết hàng hóa
    [Tags]      KOL-11405    tiktok   smoke   system   live    dev  api    price
    [Documentation]      1.Chọn bảng giá đồng bộ là bảng giá chug
     ...          2:Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          EXPECT: Đồng bộ Đồng bộ giá bán lên sàn
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok
    Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Lấy giá hàng hóa trên KV                  ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}      ${gia_sp_kv}    ${ma_Sku_sp_san}

[Tiktok] Kiểm tra đồng bộ giá bán khi thay đổi bảng giá đồng bộ
    [Tags]      KOL-11406    tiktok    system   live    dev   api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá chug
     ...          2:Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3.Thay đổi bảng giá đồng bộ thành bảng giá "tiktok
     ...          EXPECT: Đồng bộ Đồng bộ giá bán lên sàn theo bảng giá tiktok
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok
    Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Kiểm tra bảng giá đã được tạo             AutoPricebook
    Lấy id bảng giá                           AutoPricebook
    Lấy id hàng hóa trên KV                   ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}        ${ma_sp_kv}
    Thay đổi giá bán theo VND trong bảng giá qua API               AutoPricebook       20000         ${pricebook_id}
    Get giá hàng hóa trong bảng giá qua API                        ${pricebook_id}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok               ${pricebook_id}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}       ${gia_moi}    ${ma_Sku_sp_san}
    [Teardown]    Run keywords                Lấy thông tin cấu hình thiết lập          tiktok
    ...     AND                               Bật đồng bộ giá      tiktok     bang_gia=0

[Tiktok] Kiểm tra đồng bộ giá khi update giá tại " Thiết lập giá "
    [Tags]       KOL-11410    tiktok    system   live    dev    api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá "tiktok"
     ...          2:Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3. Update giá bán của hàng hóa A trong bảng giá tiktok
     ...          EXPECT: Đồng bộ Đồng bộ giá bán  lên sàn theo bảng giá tiktok
     Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
     Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
     Kiểm tra bảng giá đã được tạo             AutoPricebook
     Lấy id bảng giá                           AutoPricebook
     Lấy id hàng hóa trên KV                   ${ma_sp_kv}
     Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}        ${ma_sp_kv}
     Lấy thông tin cấu hình thiết lập          tiktok
     Bật đồng bộ giá                           tiktok               ${pricebook_id}
     Thay đổi giá bán theo VND trong bảng giá qua API               AutoPricebook        10000         ${pricebook_id}
     Get giá hàng hóa trong bảng giá qua API                        ${pricebook_id}      ${ma_sp_kv}
     Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}       ${gia_moi}    ${ma_Sku_sp_san}
    [Teardown]    Run keywords                Lấy thông tin cấu hình thiết lập          tiktok
    ...     AND                               Bật đồng bộ giá      tiktok     bang_gia=0

[Tiktok] Kiểm tra đồng bộ giá khi tắt tính năng đồng bộ giá
    [Tags]       KOL-11411   tiktok   system   live    dev   api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá tiktok
     ...          2. Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3. Update giá bán của hàng hóa A
     ...          EXPECT: Không đồng bộ giá bán lên sàn
    Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Kiểm tra bảng giá đã được tạo             AutoPricebook
    Lấy id bảng giá                           AutoPricebook
    Lấy id hàng hóa trên KV                   ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập          tiktok
    Tắt đồng bộ giá                           tiktok
    Lấy giá hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}
    Thay đổi giá bán theo VND trong bảng giá qua API               AutoPricebook        30000         ${pricebook_id}
    Kiểm tra không đồng bộ giá lên sàn tiktok qua API              ${tiktok_shop}       ${ma_Sku_sp_san}
    [Teardown]    Run keywords                Lấy thông tin cấu hình thiết lập          tiktok
    ...     AND                               Bật đồng bộ giá      tiktok     bang_gia=0

[Tiktok] Kiểm tra đồng bộ giá khi ngừng hoạt động bảng giá
    [Tags]       KOL-11407   tiktok    system   live    dev   api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá tiktok
     ...          2. Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3. Thiết lập giá => bảng giá tiktok=> Ngừng hoạt động bảng giá
     ...          3. Danh muc hàng hóa >> cập nhật hàng hóa
     ...          EXPECT: Đồng bộ giá bán không thành công , báo lỗi bảng giá đã ngừng hoạt động
    Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Kiểm tra bảng giá đã được tạo             AutoPricebook
    Lấy id bảng giá                           AutoPricebook
    Lấy id hàng hóa trên KV                   ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok               ${pricebook_id}
    Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}         ${ma_sp_kv}
    Get giá hàng hóa trong bảng giá qua API                        ${pricebook_id}     ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}      ${gia_moi}    ${ma_Sku_sp_san}
    Ngừng hoạt động bảng giá                  AutoPricebook
    Lấy giá hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}
    Cập nhật giá hàng hóa API                 ${ma_sp_kv}        pro      50000
    Kiểm tra không đồng bộ giá lên sàn tiktok qua API              ${tiktok_shop}       ${ma_Sku_sp_san}
    Kiểm tra Lịch sử thao tác đồng bộ         Đồng bộ thông tin giá bán hàng hóa KHÔNG thành công: Tiktok shop: ${tiktok_shop}, Bảng giá bán không hợp lệ : Bảng giá bán AutoPricebook không được bật
    [Teardown]    Active hoạt động bảng giá                 AutoPricebook

[Tiktok] Kiểm tra đồng bộ giá bán khi bảng giá bị xóa
    [Tags]       KOL-11413   tiktok      system   live    dev    api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá tiktok
     ...          2. Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3. Thiết lập giá => bảng giá tiktok=> Xóa bảng giá tiktok
     ...          3. Danh muc hàng hóa >> cập nhật hàng hóa
     ...          EXPECT: Đồng bộ giá bán không thành công , báo lỗi bảng giá đã ngừng hoạt động
    Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Kiểm tra bảng giá đã được tạo             tiktok
    Lấy id bảng giá                           tiktok
    Lấy id hàng hóa trên KV                   ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}        ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok               ${pricebook_id}
    Lấy giá hàng hóa trên KV                  ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}      ${gia_sp_kv}    ${ma_Sku_sp_san}
    Xóa bảng giá qua API                      tiktok
    Lấy giá hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}
    Cập nhật giá hàng hóa API                 ${ma_sp_kv}          pro      60000
    Kiểm tra không đồng bộ giá lên sàn tiktok qua API              ${tiktok_shop}       ${ma_Sku_sp_san}
    Kiểm tra Lịch sử thao tác đồng bộ         Đồng bộ thông tin giá bán hàng hóa KHÔNG thành công: Tiktok shop: ${tiktok_shop}, Bảng giá bán không hợp lệ
    [Teardown]    Run keywords                Lấy thông tin cấu hình thiết lập          tiktok
    ...     AND                               Bật đồng bộ giá      tiktok     bang_gia=0

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Arguments]     ${input_tiktok}      ${gia}               ${input_product}=${ma_Sku_sp_san}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}=${ma_Sku_sp_san}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..original_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Lấy giá hàng hóa trên sàn
    [Arguments]      ${input_tiktok}        ${input_product}=${ma_Sku_sp_san}
    ${response}      Get item information via tiktok api   ${input_tiktok}        ${input_product}
    ${gia_cu}        Get data from response json           ${response.json()}     $..original_price
    set test variable    ${gia_cu}

Kiểm tra không đồng bộ giá lên sàn tiktok qua API
    [Arguments]      ${input_tiktok}        ${input_product}=${ma_Sku_sp_san}
    ${response}      Get item information via tiktok api   ${input_tiktok}        ${input_product}
    ${gia_tiktok}        Get data from response json           ${response.json()}     $..original_price
    wait until keyword succeeds    ${retry}x    ${retry_interval}      should be equal as numbers           ${gia_tiktok}         ${gia_cu}


Kiểm tra Lịch sử thao tác đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra nội dung đồng bộ trên lịch sử thao tác
    [Arguments]    @{noi_dung}
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Kiểm tra nội dung lịch sử thao tác     @{noi_dung}
        exit for loop if     ${check}
        run keyword if      '${check}'=='False'    sleep     ${retry_interval}
        run keyword if      '${i}'=='3'    FAIL      Chưa có LSTT đồng bộ tồn
    END
