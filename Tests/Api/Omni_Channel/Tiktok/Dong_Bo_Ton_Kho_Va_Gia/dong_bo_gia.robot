*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Api/api_danhmuc_hanghoa.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup           Login qua API
*** Variables ***
${id_bang_gia_chung}            0
${ma_sp_kv}           AUTOinventoryCaseTIKTOK
${ten_sp_kv}          AUTOinventoryCaseTIKTOK
${ma_Sku_sp_san}      AUTOinventoryCase

*** Test Cases ***
[Tiktok] Kiểm tra đồng bộ giá bán khi liên kết hàng hóa
    [Tags]      KOL-11405    tiktok   smoke   system   live    dev    quick  api    price
    [Documentation]      1.Chọn bảng giá đồng bộ là bảng giá chug
     ...          2:Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          EXPECT: Đồng bộ Đồng bộ giá bán lên sàn , ghi nhận lịch sử thao tác đồng bộ
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Lấy giá hàng hóa trên KV                  ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}      ${gia_sp_kv}    ${ma_Sku_sp_san}
    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: Giá bán:${gia_sp_kv}

[Tiktok] Kiểm tra đồng bộ giá bán khi thay đổi bảng giá đồng bộ
    [Tags]      KOL-11406    tiktok      system   live    dev    quick  api    price
    [Documentation]   1.Chọn bảng giá đồng bộ là bảng giá chug
     ...          2:Liên kết hàng hóa A với hàng hóa B trên sàn
     ...          3.Thay đổi bảng giá đồng bộ thành bảng giá "tiktok
     ...          EXPECT: Đồng bộ Đồng bộ giá bán lên sàn theo bảng giá tiktok , ghi nhận lịch sử thao tác đồng bộ
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
    Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
    Lấy id bảng giá                           AutoPricebook
    Lấy id hàng hóa trên KV                   ${ma_sp_kv}
    Thêm mới hàng hóa vào bảng giá qua API    ${pricebook_id}      ${id_sp_KV}
    Thay đổi giá bán theo VND trong bảng giá qua API               AutoPricebook       20000         ${pricebook_id}
    Get thông tin bảng giá qua API            ${pricebook_id}      ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ giá                           tiktok               ${pricebook_id}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                 ${tiktok_shop}       ${gia_moi}    ${ma_Sku_sp_san}
    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: Giá bán:${gia_moi}


*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Arguments]     ${input_tiktok}      ${gia}               ${input_product}=${ma_Sku_sp_san}
    wait until keyword succeeds    8x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}=${ma_Sku_sp_san}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..original_price
    should be equal as numbers    ${gia_tiktok}      ${gia}

Kiểm tra Lịch sử đồng bộ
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
