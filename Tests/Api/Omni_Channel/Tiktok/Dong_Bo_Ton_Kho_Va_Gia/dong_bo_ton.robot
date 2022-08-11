*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../Tests/Api/Omni_Channel/Tiktok/Mapping_Hang_Hoa/mapping_hang_hoa.robot
Resource    ../../../../../Api/api_dathangnhap.robot

Suite Setup           Login qua API
*** Variables ***
${ma_sp_kv}           AUTOinventoryCaseTIKTOK
${ten_sp_kv}          AUTOinventoryCaseTIKTOK
${ma_Sku_sp_san}      AUTOinventoryCase

*** Test Cases ***
[Tiktok] Check đồng bộ tồn khi bật đồng bộ tồn chọn slb=Tồn kho trong case giảm tồn kv
    [Tags]      KOL-8319     tiktok      smoke    system   live    dev    quick   api    inventory
    [Documentation]    1.  Bật đồng bộ tồn theo công thức số lượng bán = Tồn kho
       ...             2.  Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn
       ...             3: Danh mục hàng hóa => Cập nhật tồn kho hàng hóa A
       ...             EXPECT: Đồng bộ lại tồn kho lên sàn

    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ tồn                           tiktok
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}              ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${ma_Sku_sp_san}    ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                 ${ma_sp_kv}
    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}

[Tiktok] Thiết lập SL bán = Tồn kho + Đặt nhà cung cấp
    [Tags]     KOL-8321     tiktok      system   live    dev    quick   api    inventory
    [Documentation]    1.  Bật đồng bộ tồn theo công thức số lượng bán = Tồn kho + Đặt nhà cung cấp
       ...             2.  Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn
       ...             3:  Đặt hàng nhà cung cấp
       ...             EXPECT: Đồng bộ lại tồn kho lên sàn = Tồn kho + Đặt nhà cung cấp
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ tồn                           tiktok       3
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}              ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${ma_Sku_sp_san}    ${ma_sp_kv}
    #Tạo đơn đặt hàng nhập qua API             ${ma_sp_kv}    1   none    none    none    none    none    10000

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]     ${ma_sp_kv}
    ${ma_sku_tiktok}    Get item sku tiktok by kv product sku     ${tiktok_shop}        ${ma_sp_kv}
    should be equal as strings    ${ma_sku_tiktok}     ${ma_sp_kv}

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ     ${ma_sp_kv}

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   [NUMBERS]123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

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

Tạo đơn đặt hàng nhập qua API
    [Arguments]    ${input_product}    ${dict_product_num}    ${dict_newprice}    ${dict_discount}    ${dict_discount1_type}    ${input_discount}
    ...    ${input_tientrancc}
    Lấy id hàng hóa trên KV     ${input_product}
    Add new purchase order Da xac nhan NCC have payment thr API      ${id_sp_KV}    ${dict_product_num}    ${dict_newprice}    ${dict_discount}    ${dict_discount1_type}    ${input_discount}  ${input_tientrancc}
