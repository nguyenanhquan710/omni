*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    ../../../../../Api/api_dathangnhap.robot
Resource    ../../../../../Api/api_danhmuc_hanghoa.robot

Suite Setup           Login qua API
*** Variables ***
${ma_sp_kv}           AUTOinventoryCaseTIKTOK
${ten_sp_kv}          Nước hoa thiên nhiên handmade - Mùi hoa lavender - KOL Auto - Default
${ma_Sku_sp_san}      AUTOinventoryCase

*** Test Cases ***
[Tiktok] Check đồng bộ tồn khi bật đồng bộ tồn chọn slb=Tồn kho trong case giảm tồn kv
    [Tags]      KOL-8319     tiktok      smoke    system   live    dev   api    inventory
    [Documentation]    1.  Bật đồng bộ tồn theo công thức số lượng bán = Tồn kho
       ...             2.  Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn
       ...             3: Danh mục hàng hóa => Cập nhật tồn kho hàng hóa A
       ...             EXPECT: Đồng bộ lại tồn kho lên sàn
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ tồn                           tiktok
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}              ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${ma_Sku_sp_san}    ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                 ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                 ${tiktok_shop}     ${ma_Sku_sp_san}
#    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}

[Tiktok] Thiết lập SL bán = Tồn kho + Đặt nhà cung cấp
    [Tags]     KOL-8321    tiktok    system   live   api   inventory   dev
    [Documentation]    1.  Bật đồng bộ tồn theo công thức số lượng bán = Tồn kho + Đặt nhà cung cấp
       ...             2.  Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn
       ...             3:  Đặt hàng nhà cung cấp
       ...             EXPECT: Đồng bộ lại tồn kho lên sàn = Tồn kho + Đặt nhà cung cấp
    Kiểm tra nhà cung cấp đã được tạo         Nhà cung cấp 1
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ tồn                           tiktok       3
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}              ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${ma_Sku_sp_san}    ${ma_sp_kv}
    Tạo đơn đặt hàng nhập trên KV qua API     ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV               ${ma_sp_kv}
    Lấy thông tin đặt hàng nhập hh KV         ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho công đặt hàng nhập thông qua API     ${tiktok_shop}     ${ma_Sku_sp_san}
    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: SL sẵn bán: ${ton_cong_dathangnhap}

[Tiktok] Check đồng bộ tồn khi bật đồng bộ tồn chọn slb=Tồn kho - Khách đặt
    [Tags]     KOL-8320  tiktok   system   live   api   inventory  #dev
    [Documentation]    1.  Bật đồng bộ tồn theo công thức số lượng bán = Tồn kho - KH đặt
       ...             2.  Hàng hóa A là hàng ở KV đã mapping với hàng hóa A trên sàn
       ...             3:  Đặt hàng trên KV
       ...             EXPECT: Đồng bộ lại tồn kho lên sàn = Tồn kho - KH đặt
    Lấy thông tin cấu hình thiết lập          tiktok
    Bật đồng bộ tồn                           tiktok       2
    kiểm tra hàng hóa kv đã được tạo          ${ma_sp_kv}              ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok           ${tiktok_shop}     ${ma_Sku_sp_san}    ${ma_sp_kv}
#    Tạo đơn đặt hàng qua API                  ${ma_sp_kv}
    Tạo đơn đặt hàng MHBH                     ${ma_sp_kv}     1
    Lấy thông tin tồn kho hh KV               ${ma_sp_kv}
    Lấy thông tin khách hàng đặt hh KV        ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho trừ đặt hàng thông qua API       ${tiktok_shop}     ${ma_Sku_sp_san}
    Kiểm tra Lịch sử đồng bộ                  ${ma_sp_kv} thành công: SL sẵn bán: ${ton_tru_dat}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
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
    ${tinh_ton}                  generate random string      3   123456789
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

Tạo đơn đặt hàng nhập trên KV qua API
    [Arguments]     ${input_product}
    Lấy id hàng hóa trên KV     ${input_product}
    Tạo phiếu nhập hàng cho hàng hóa thường      ${input_product}    Nhà cung cấp 1    5
#    Tạo đơn đặt hàng nhập qua API

Kiểm tra đồng bộ tồn kho trên tiktok thông qua API
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok   ${input_tiktok}     ${input_product}

Kiểm tra đồng bộ tồn kho trên tiktok
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
    should be equal as numbers    ${ton_tiktok}     ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho công đặt hàng nhập thông qua API
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    wait until keyword succeeds     ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho công đặt hàng nhập   ${input_tiktok}     ${input_product}

Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho công đặt hàng nhập
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    ${ton_cong_dathangnhap}   evaluate   ${ton_kho}+${dat_hang_nhap}
    set test variable          ${ton_cong_dathangnhap}     ${ton_cong_dathangnhap}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json           ${response.json()}     $..available_stock
    should be equal as numbers        ${ton_tiktok}        ${ton_cong_dathangnhap}

Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho trừ đặt hàng thông qua API
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    wait until keyword succeeds   ${retry}x     ${retry_interval}   Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho trừ đặt hàng   ${input_tiktok}     ${input_product}

Kiểm tra đồng bộ tồn kho trên tiktok theo công thức tồn kho trừ đặt hàng
    [Arguments]     ${input_tiktok}     ${input_product}=${ma_Sku_sp_san}
    ${ton_tru_dat}   evaluate     ${ton_kho}-${KH_dat}
    ${ton_tru_dat}   set variable if    ${ton_tru_dat}<0   0   ${ton_tru_dat}
    set test variable             ${ton_tru_dat}   ${ton_tru_dat}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
    should be equal as numbers    ${ton_tiktok}    ${ton_tru_dat}

Tạo đơn đặt hàng qua API
   [Arguments]              ${input_ma_hang}
   Add new order frm API     none      ${input_ma_hang}         1             0

Lấy thông tin tồn kho hh KV
     [Arguments]     ${ma_hh_kv}      ${branch_name}=default
     ${ton_kho}            Lấy thông tin tồn kho hh KV qua API       ${ma_hh_kv}
     set test variable     ${ton_kho}       ${ton_kho}

Lấy thông tin khách hàng đặt hh KV
     [Arguments]     ${ma_hh_kv}
     ${KH_dat}             Lấy thông tin khách hàng đặt qua API     ${ma_hh_kv}
     set test variable     ${KH_dat}        ${KH_dat}

Lấy thông tin đặt hàng nhập hh KV
     [Arguments]      ${ma_hh_kv}
     ${dat_hang_nhap}       Lấy thông tin đặt hàng nhập qua API       ${ma_hh_kv}
     set test variable      ${dat_hang_nhap}      ${dat_hang_nhap}

Tạo đơn đặt hàng MHBH
    [Arguments]      ${ma_hh_kv}    ${so_luong}
    ${order_code}    API tạo đơn đặt hàng tại màn hình bán hàng live    0145789545    ${ma_hh_kv}    ${so_luong}
    set test variable     ${order_code}     ${order_code}