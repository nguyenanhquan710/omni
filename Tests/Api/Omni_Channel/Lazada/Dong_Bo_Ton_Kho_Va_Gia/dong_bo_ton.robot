*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Library     ../../../../../Common/Lib/number.py
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
#Resource    ../../../../Omni_Channel/Lazada/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_lazada}     02468
${ten_sp_kv}         Đồng bộ tồn kho trên Lazada 1625
${ten_sp_lazada}     Hoa Tai Nữ Thiên Nga
${ma_sp_kv}          lzd10367262739INVEN
###KOL-10269####
${ma_sp_kv_10269}           AUTOLazadaMapping
${ma_sp_kv1_10269}          AUTOLazadaMapping1
${ten_sp_kv}          AUTO mapping Lazada
${ten_nhom}           auto_test

*** Test Cases ***
[Lazada] Đồng bộ tồn kho trên Lazada
    [Tags]   KOL-1625    lazada      smoke    system    live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ tồn                             lazada
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra Lịch sử đồng bộ                    Số lượng sẵn bán: = Tồn kho - ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API        ${ma_sku_lazada}     ${ton_moi}

[Lazada] Kiểm tra đồng bộ tồn kho LZD sau khi thực hiện liên kết hàng hóa
    [Tags]   KOL-10265    lazada   system  live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                  ${ma_sp_kv}         ${ten_sp_kv}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn             ${ma_sku_lazada}
    Thay đổi tồn của sản phẩm                                    ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                             lazada
    Bật đồng bộ tồn                                              lazada
    Lấy item id của sản phẩm                                     ${lazada_shop}       ${ten_sp_kv}
    Mapping hàng hóa trên sàn                                    ${ma_sku_lazada}     ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                                  ${ma_sp_kv}
    Kiểm tra Lịch sử đồng bộ                                     Đồng bộ thông tin số lượng hàng hóa sẵn bán: Lazada shop: huyenbeory@gmail.com,
    ...                                                          Số lượng sẵn bán: = Tồn kho - ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API           ${ma_sku_lazada}    ${ton_kho}

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10267    lazada     system    live   api    inventory    #dev
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
   Tạo biến hàng hóa sàn và KV                                   BSXAuto1234        10267dSpmoiLazada    Lazada đồng bộ tồn 10267 LZD
   Kiểm tra hàng hóa KV đã được tạo                              ${ma_hh_KV}        ${ten_hh_KV}
   Tạo đơn đặt hàng MHBH                                         ${ma_hh_KV}        3
   Lấy thông tin cấu hình thiết lập                              lazada
   Bật đồng bộ tồn                                               lazada             2
   Lấy item id của sản phẩm                                      ${lazada_shop}     ${ma_hh_KV}
   Mapping hàng hóa trên sàn                                     ${sku_hh_san}      ${ma_hh_kv}
   Lấy thông tin tồn kho hh KV                                   ${ma_hh_kv}
   Lấy thông tin khách hàng đặt hh KV                            ${ma_hh_kv}
   Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng         ${ma_hh_kv}
   [Teardown]      run keyword and ignore error     Delete order frm Order code     ${order_code}

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]     KOL-10269    lazada      system  live    dev   api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa B1 KV đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng B1 thành B2 (hàng B2 là hàng trên lazada) cũng trùng với hàng hóa trên sàn lazada
       ...             Expected Result: Tự động xóa mapping hàng hóa A1 với hàng B1 và mapping B1 với hàng A2 . Đồng bộ tồn kho lên sàn
    [Setup]      run keyword and ignore error                           Cập nhật mã hàng hóa qua API       GHDT0011       pro     lazadaKOL10269xlkhh
    Tạo biến hàng hóa sàn và KV                                         222222222            lazadaKOL10269xlkhh    KOL-10269 lazada đồng bộ tồn khi thay đổi sku
                                                                        ...                     ten_bien_sku=sku_sp_1     ten_sp_san=ten_hh_san_1
    Tạo biến hàng hóa sàn và KV                                         GHDT0011            lazadaKOL10269xlkhh     KOL-10269 lazada đồng bộ tồn khi thay đổi sku
                                                                        ...                      ten_bien_sku=sku_sp_2     ten_sp_san=ten_hh_san_2
    Kiểm tra hàng hóa KV đã được tạo                                    ${ma_hh_KV}         ${ten_hh_KV}
    Lấy thông tin cấu hình thiết lập                                    lazada
    Bật đồng bộ tồn                                                     lazada
    Lấy thông tin cấu hình thiết lập                                    lazada
    #Bật tự động xóa liên kết khi mã hàng thay đổi
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi            lazada                    auto_delete_mapping_product=${True}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_1}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_2}
    # st1: Hàng hóa KV B1  đang liên kết với hàng hóa A1 trên sàn
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada            ${sku_sp_1}             ${ma_hh_KV}
    Kiểm tra hàng hóa đã tự động mapping qua API                        ${sku_sp_1}             ${ma_hh_KV}
    # Update mã hàng ${ma_hh_KV} thành ${sku_sp_2} trùng với hàng hóa trên sàn lazada
    Lấy thông tin cấu hình thiết lập                                    lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                  lazada                    auto_mapping_product=${True}
    Cập nhật mã hàng hóa qua API                                        ${ma_hh_KV}       pro     ${sku_sp_2}     # SAU key này mã hh bị đổi từ  ${ma_hh_KV} -> ${sku_sp_2}
    # Tự động xóa mapping hàng hóa A1 với hàng C1, và mapping A1 với C1
    Kiểm tra hàng hóa đã tự động xóa mapping                            ${sku_sp_1}         ${sku_sp_2}
    Kiểm tra hàng hóa đã tự động mapping qua API                        ${sku_sp_2}         ${sku_sp_2}
    #  Đồng bộ tồn kho lên sàn
    Lấy thông tin tồn kho hh KV                                         ${sku_sp_2}
    Lấy item id của sản phẩm                                            ${lazada_shop}       ${sku_sp_2}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API                  GHDT0011      ${ton_kho}
    [Teardown]     run keywords         Lấy thông tin cấu hình thiết lập                lazada
    ...     AND    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi             lazada                    auto_delete_mapping_product=${False}
    ...     AND    Cập nhật mã hàng hóa qua API       ${sku_sp_2}       pro     ${ma_hh_KV}    # đổi lại mã hh

[Lazada] Kiểm tra đồng bộ tồn kho với hàng dịch vụ
    [Documentation]     1: Hàng hóa mã B1 là hàng dịch vụ  trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng dịch vụ             -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10271    lazada      system  live    dev   api    inventory
    Kiểm tra số lượng hàng trước đồng bộ                                        combo10270      0
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            1039720
    Kiểm tra HH dịch vụ đã được tạo                                             1039720             LAZADA đồng bộ tồn kho với hàng dịch vụ 10271
    Lấy thông tin cấu hình thiết lập                                            lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                          lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                1039720             1039720
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin giá bán hàng hóa: Lazada shop: huyenbeory@gmail.com, Bảng giá bán:
    ...                                                                         Bảng giá khuyến mãi: Bảng giá chung - 1039720 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                       1039720             1039720

[Lazada] Kiểm tra đồng bộ tồn kho với hàng Combo
    [Documentation]     1: 1: Hàng hóa mã A1 là hàng combo trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng combo            -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10270    lazada     system  live    dev   api    inventory
    Kiểm tra số lượng hàng trước đồng bộ                                    combo10270      0
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        combo10270
    Kiểm tra hàng hóa KV đã được tạo                                        TP01macombo10270                hàng thành phần 01 combo10270
    Kiểm tra hàng hóa KV đã được tạo                                        TP02macombo10270                hàng thành phần 02 combo10270
    Lấy thông tin cấu hình thiết lập                                        lazada
    Kiểm tra hàng combo đã được tạo                                         combo10270                      KT Đồng bộ tồn kho lzd combo10270       TP01macombo10270        TP02macombo10270
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                             combo10270          combo10270
    Kiểm tra Lịch sử đồng bộ                         Đồng bộ thông tin giá bán hàng hóa: Lazada shop: huyenbeory@gmail.com, Bảng giá bán:
    ...                                                                     Bảng giá khuyến mãi: Bảng giá chung - combo10270 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                   combo10270                      combo10270

[Lazada] Kiểm tra đồng bộ tồn kho và giá bán khi update hàng hóa tại chi nhánh khác chi nhánh chọn đồng bộ
    [Documentation]    1: Chọn bảng giá đồng bộ : Bảng giá  LZDáp dụng trên toàn chi nhánh  , chi nhánh đồng bộ là : cn1
        ...            2: Hàng hóa A có tồn 10, giá 10k thuộc bảng giá  LZD đang liên kết với hàng hóa trên sàn 3: Tại CN2 => Update tồn kho = 11 và giá bán = 12k
        ...            4: Kiểm tra đồng bộ tồn, giá lên sàn
        ...            EXPECT: -Không đồng bộ tồn kho = 11 lên sàn + không có LSTT đồng bộtồn kho        -Đồng bộ giá bán = 12k lên sàn  và có LSTT đồng bộ thành công
    [Tags]     KOL-10272    lazada     system  live    dev   api    inventory
    Tạo biến hàng hóa sàn và KV                         208514               LazadaKOL10272chinhanhA           Hàng hóa KOL-10272 Lazada đồng bộ tồn khác chi nhánh
    Kiểm tra hàng hóa KV đã được tạo                    ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm chi nhánh đã được tạo                          Chi nhánh A
    Lấy thông tin cấu hình thiết lập                    lazada
    Bật đồng bộ giá                                     lazada      0
    Lấy thông tin cấu hình thiết lập                    lazada
    Bật đồng bộ tồn                                     lazada
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                        ${sku_hh_san}               ${ma_hh_KV}
    Kiểm tra hàng hóa đã mapping                        ${sku_hh_san}               ${ma_hh_KV}
    Tạo giá bán ngẫu nhiên
    Update product thr API                              none  	${ma_hh_KV}     none          ${gia_moi}   444      branch_name=Chi nhánh A
#    Kiểm tra Lịch sử đồng bộ                            Đồng bộ thông tin giá bán hàng hóa: Lazada shop: ${lazada_shop}, Bảng giá bán: - ${ma_hh_KV} thành công: Giá bán: ${gia_moi_kv}
    Lấy item id của sản phẩm                            ${lazada_shop}          ${ma_sp_kv}
    Kiểm tra không đồng bộ tồn KV lên sàn               ${ma_hh_KV}             ${sku_hh_san}    branch_name=Chi nhánh A
    Kiểm tra đồng bộ giá trên Lazada thông qua API                              ${sku_hh_san}          ${gia_moi}
*** Keywords ***
Kiểm tra số lượng hàng trước đồng bộ
    [Arguments]     ${sku_sp_san}     ${unexpect_inven}
    ${inven_0}    Lấy thông tin tồn kho của sp trên sàn lazada     ${sku_sp_san}
    should not be equal as strings     ${inven_0}     ${unexpect_inven}

Kiểm tra hàng hóa đã tự động mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Kiểm tra hàng hóa đã tự động xóa mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${retry_1}         evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}        ${sku_sp_san}
        ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":""
        exit for loop if    ${check}
        run keyword if     '${check}'=='False'    sleep   ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Hàng hóa chưa ${sku_sp_san} tự động xóa mapping với ${ma_hh_kv}
    END

Tạo đơn đặt hàng MHBH
    [Arguments]      ${ma_hh_kv}    ${so_luong}
    ${order_code}    API tạo đơn đặt hàng tại màn hình bán hàng live    0145789545    ${ma_hh_kv}    ${so_luong}
    set test variable     ${order_code}     ${order_code}

Tạo giá bán ngẫu nhiên
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    ${gia_moi_kv}    format_vnd_price    ${gia_moi}
    set test variable           ${gia_moi_kv}     ${gia_moi_kv}

Kiểm chi nhánh đã được tạo
    [Documentation]     Những gian hàng bình thường chỉ có thể tạo tối đa 2 chi nhánh, keyword này sẽ Fail nếu gian hàng đã tồn tại 2 chi nhánh trước đó rồi
    [Arguments]     ${branch_name}
    ${brch_id}      Get BranchID by BranchName    ${branch_name}
    run keyword if     '${brch_id}'=='0'     create new branch     ${branch_name}    1A - Yết Kiêu
    ...     Quận Hoàn Kiếm     phường Trần Hưng Đạo      0913121212

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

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

Kiểm tra hàng combo đã được tạo
    [Arguments]     ${ma_hh_combo}    ${ten_hh_combo}     ${ma_hh_combo1}    ${ma_hh_combo2}    ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ten_hh_combo}
    run keyword if    '${get_pr_id_1}'=='0'    Add combo    ${ma_hh_combo}     ${ten_hh_combo}    ${nhom_hh}    100000    ${ma_hh_combo1}    50    ${ma_hh_combo2}    30

Kiểm tra không đồng bộ tồn KV lên sàn
    [Documentation]     thời gian kiểm tra khoảng 75s
    [Arguments]         ${ma_hh_kv}      ${sku_sp_san}     ${branch_name}=default
    ${inven_0}    Lấy thông tin tồn kho của sp trên sàn lazada     ${sku_sp_san}
    FOR    ${i}    IN RANGE     ${retry}
        ${ton_sp_san}     Lấy thông tin tồn kho của sp trên sàn lazada     ${sku_sp_san}
        Lấy thông tin tồn kho hh KV    ${ma_hh_kv}     ${branch_name}
        ${check}    run keyword and return status    should not be equal as strings     ${ton_kho}    ${ton_sp_san}
        run keyword if     '${check}'=='False'    fail    vẫn đồng bộ tồn lên sàn ${ton_kho}=${ton_sp_san}
        run keyword if     '${check}'=='True'       Sleep    ${retry_interval}
        should be equal as strings      ${inven_0}    ${ton_sp_san}
        exit for loop if      '${i}'=='3'
    END

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada          ${lazada_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra HH dịch vụ đã được tạo
    [Arguments]     ${ma_hh_service}    ${ten_hh_service}         ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_service}
    run keyword if    '${get_pr_id_1}'=='0'    add service     ${ma_hh_service}    ${ten_hh_service}    ${nhom_hh}    100000    50000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error          wait until keyword succeeds    2x    5s   Xóa mapping HH Lazada bằng sản phẩm trên sàn        ${lazada_shop}       ${item_id}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada           ${ma_sku_lazada}  ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    ${gia_cu}      catenate     ${response.json()['data']['skus'][0]['price']}
    ${gia_moi}     evaluate     ${gia_cu}+1000
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${lazada_shop}   ${ma_sp_kv}
    ${item_id}      ${parent_item_id}         Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    [Return]    ${item_id}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    [Arguments]     ${ma_sku_san}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada     ${ma_sku_san}    ${ton}

Kiểm tra đồng bộ tồn kho trên Lazada
    [Arguments]     ${ma_sku_san}    ${ton}
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_san}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${response}     Get item information via Lazada api     ${parent_item_id}[0]   ${item_id}[0]
    log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton}

Kiểm tra đồng bộ giá trên Lazada thông qua API
    [Arguments]     ${ma_sku_san}    ${gia_moi}
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Lazada    ${ma_sku_san}    ${gia_moi}

Kiểm tra đồng bộ giá trên Lazada
    [Arguments]     ${ma_sku_san}     ${gia_moi}
    ${res}     api_lazada.API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}    ${ma_sku_san}
    ${item_id}      get value from json     ${res.json()}     $.Data..ItemId
    ${parent_item_id}    get value from json     ${res.json()}    $.Data..ParentItemId
    ${response}     Get item information via lazada api     ${parent_item_id}[0]   ${item_id}[0]
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds     ${retry}x     ${retry_interval}        Kiểm tra tồn kho theo công thức      ${ma_sp_kv}

Kiểm tra tồn kho theo công thức
    [Arguments]    ${ma_sp_kv}
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${item_id}  ${parent_item_id}   Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}   ${ma_sp_kv}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    Log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_tru_dat}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    wait until keyword succeeds    ${retry}x     ${retry_interval}         Kiểm tra hh KV đã liên kết với sàn          ${sku_sp_san}    ${ma_hh_KV}

Kiểm tra hh KV đã liên kết với sàn
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada            ${lazada_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Lấy thông tin tồn kho hh KV
     [Arguments]     ${ma_hh_kv}       ${branch_name}=default
     ${ton_kho}            Lấy thông tin tồn kho hh KV qua API       ${ma_hh_kv}    branch_name=${branch_name}
     set test variable     ${ton_kho}       ${ton_kho}

Lấy thông tin khách hàng đặt hh KV
     [Arguments]     ${ma_hh_kv}
     ${KH_dat}             Lấy thông tin khách hàng đặt qua API     ${ma_hh_kv}
     set test variable     ${KH_dat}        ${KH_dat}