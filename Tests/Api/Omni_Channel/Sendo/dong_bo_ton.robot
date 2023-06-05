*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Library     ../../../../Common/Lib/number.py
Resource    ../../../../Api/api_lich_su_thao_tac.robot
Suite Setup        Run keywords     Login qua API
...                AND              Delete product thr API                      ${ma_sp_kv_dong_bo_ton}
...                AND              Kiểm tra hàng hóa KV đã được tạo            ${ma_sp_kv_dong_bo_ton}         ${ma_sp_kv_dong_bo_ton}
*** Variables ***
${ma_sku_sendo_dong_bo_gia}     1481_46722643
${ma_sp_kv_dong_bo_ton}         AUTOTLGBcaseSendo

*** Test Cases ***
[Sendo] Đồng bộ tồn kho trên Sendo
    [Tags]   KOL-1628  sendo    system  smoke   live   api    inventory
    Lấy thông tin cấu hình thiết lập                                            sendo
    Bật đồng bộ tồn                                                             sendo
    Mapping hàng hóa trên sàn                                                   ${ma_sku_sendo_dong_bo_gia}     ${ma_sp_kv_dong_bo_ton}
    Lấy item id của sản phẩm                                                    ${sendo_shop}                   ${ma_sp_kv_dong_bo_ton}
    Thay đổi tồn của sản phẩm                                                   ${ma_sp_kv_dong_bo_ton}
    Kiểm tra đồng bộ tồn kho trên Sendo thông qua API

[Sendo] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
    [Tags]   KOL-10317  sendo    system     live   api    inventory
    Tạo đơn đặt hàng MHBH                                                        ${ma_sp_kv_dong_bo_ton}     3
    Lấy thông tin cấu hình thiết lập                                             sendo
    Bật đồng bộ tồn                                                              sendo     2
    Mapping hàng hóa trên sàn                                                    ${ma_sku_sendo_dong_bo_gia}  ${ma_sp_kv_dong_bo_ton}
    Lấy item id của sản phẩm                                                     ${sendo_shop}   ${ma_sp_kv_dong_bo_ton}
    Lấy thông tin tồn kho hh KV                                                  ${ma_sp_kv_dong_bo_ton}
    Lấy thông tin khách hàng đặt hh KV                                           ${ma_sp_kv_dong_bo_ton}
    Kiểm tra đồng bộ tồn kho trên Sendo theo công thức tồn kho trừ đặt hàng
    [Teardown]     run keyword and ignore error     Delete order frm Order code     ${order_code}

[Sendo] Kiểm tra đồng bộ tồn kho và giá bán khi update hàng hóa tại chi nhánh khác chi nhánh chọn đồng bộ
    [Documentation]     1: Chọn bảng giá đồng bộ : Bảng giá  sendo  áp  dụng trên toàn chi nhánh  , chi nhánh đồng bộ là : cn1
        ...             2: Hàng hóa A có tồn 10, giá 10k thuộc bảng giá  sendo đang liên kết với hàng hóa trên sàn
        ...             3: Tại CN2 => Update tồn kho = 11 và giá bán = 12k4: Kiểm tra đồng bộ tồn, giá lên sàn
        ...        expect: -Không đồng bộ tồn kho = 11 lên sàn + không có LSTT đồng bộtồn kho- Đồng bộ giá bán = 12k lên sàn  và có LSTT đồng bộ thành công

    [Tags]     KOL-10322   sendo      system    live    dev   api    inventory
    Tạo biến hàng hóa sàn và KV                         SKU10423             SendoKOL10322chinhanhA           Hàng hóa KOL-10322 sendo đồng bộ tồn khác chi nhánh
    Kiểm tra hàng hóa KV đã được tạo                    ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm chi nhánh đã được tạo                          Chi nhánh A
    Lấy thông tin cấu hình thiết lập                    sendo
    Bật đồng bộ giá                                     sendo      0
    Lấy thông tin cấu hình thiết lập                    sendo
    Bật đồng bộ tồn                                     sendo
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn sendo                         ${sku_hh_san}               ${ma_hh_KV}
    Kiểm tra hàng hóa đã tự động mapping qua API        ${sku_hh_san}               ${ma_hh_KV}
    Tạo giá bán ngẫu nhiên
    Update product thr API                              none  	${ma_hh_KV}     none          ${gia_moi}   444      branch_name=Chi nhánh A
    Kiểm tra Lịch sử đồng bộ                            Đồng bộ thông tin giá bán hàng hóa: Sendo shop: ${sendo_shop}, Bảng giá bán: - ${ma_hh_KV} thành công: Giá bán: ${gia_moi_kv}
    Lấy item id của sản phẩm                            ${sendo_shop}               ${sku_hh_san}
    Kiểm tra không đồng bộ tồn KV lên sàn               ${ma_hh_KV}                 ${sku_hh_san}       branch_name=Chi nhánh A
    Kiểm tra đồng bộ giá trên Sendo thông qua API       ${item_id}                  ${gia_moi}

[Sendo] Kiểm tra đồng bộ tồn kho với hàng dịch vụ
    [Documentation]     1: Hàng hóa mã B1 là hàng dịch vụ  trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng dịch vụ             -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10321    sendo      system    live    dev   api    inventory
    Tạo biến hàng hóa sàn và KV                         5901761919264            5901761919264    Sendo đồng bộ tồn kho với hàng dịch vụ KOL-10321
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            ${sku_hh_san}
    Kiểm tra số lượng hàng trước đồng bộ                                        ${sku_hh_san}       0
    Kiểm tra HH dịch vụ đã được tạo                                             ${ma_hh_KV}         ${ten_hh_KV}
    Lấy thông tin cấu hình thiết lập                                            sendo
    Tùy chỉnh đồng bộ mapping hàng hóa                                          sendo              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                ${sku_hh_san}                 ${ma_hh_KV}
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin giá bán hàng hóa: Sendo shop: ${sendo_shop}
    ...                                                                         Bảng giá khuyến mãi: Không đồng bộ - ${ma_hh_KV} thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                       ${ma_hh_KV}       ${sku_hh_san}

[Sendo] Kiểm tra đồng bộ tồn kho với hàng combo
    [Documentation]     1: 1: Hàng hóa mã A1 là hàng combo trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng combo            -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10320    sendo    system    live    dev   api    inventory
    Tạo biến hàng hóa sàn và KV                                             SD0000001242           SD0000001242        KOL-10320 Sendo đồng bộ tồn kho với hàng combo
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        ${sku_hh_san}
    Kiểm tra số lượng hàng trước đồng bộ                                    ${sku_hh_san}           0
    Kiểm tra hàng hóa KV đã được tạo                                        TP01macombo10320                hàng thành phần sendo 01 combo10320
    Kiểm tra hàng hóa KV đã được tạo                                        TP02macombo10320                hàng thành phần sendo 02 combo10320
    Lấy thông tin cấu hình thiết lập                                        sendo
    Kiểm tra hàng combo đã được tạo                                         ${ma_hh_KV}                      ${ten_hh_KV}       TP01macombo10320        TP02macombo10320
    Tùy chỉnh đồng bộ mapping hàng hóa                                      sendo              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                            ${sku_hh_san}         ${ma_hh_KV}
    Kiểm tra Lịch sử đồng bộ                                                Đồng bộ thông tin giá bán hàng hóa: Sendo shop: ${sendo_shop}
    ...                                                                     Bảng giá khuyến mãi: Không đồng bộ - ${ma_hh_KV} thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                   ${ma_hh_KV}              ${sku_hh_san}

[Sendo] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]   KOL-10319   sendo    system    live    dev   api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa B1 KV đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng B1 thành B2 (hàng B2 là hàng trên sendo) cũng trùng với hàng hóa trên sàn Sendo
       ...             Expected Result: Tự động xóa mapping hàng hóa A1 với hàng B1 và mapping B1 với hàng A2 . Đồng bộ tồn kho lên sàn
    [Setup]     run keyword and ignore error      Cập nhật mã hàng hóa qua API                         5901761958836       pro     KOL10319xlkhh
    Tạo biến hàng hóa sàn và KV                                         5907609330789            KOL10319xlkhh    KOL-10319 sendo đồng bộ tồn khi thay đổi sku
                                                                        ...                     ten_bien_sku=sku_sp_1     ten_sp_san=ten_hh_san_1
    Tạo biến hàng hóa sàn và KV                                         5901761958836            KOL10319xlkhh     KOL-10319 sendo đồng bộ tồn khi thay đổi sku
                                                                        ...                      ten_bien_sku=sku_sp_2     ten_sp_san=ten_hh_san_2
    Kiểm tra hàng hóa KV đã được tạo                                    ${ma_hh_KV}         ${ten_hh_KV}
    Lấy thông tin cấu hình thiết lập                                    sendo
    Bật đồng bộ tồn                                                     sendo
    Lấy thông tin cấu hình thiết lập                                    sendo
    #Bật tự động xóa liên kết khi mã hàng thay đổi
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi            sendo                    auto_delete_mapping_product=${True}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_1}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_2}
    # st1: Hàng hóa KV 5901761958836  đang liên kết với hàng hóa 5907609330789 trên sàn
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo             ${sku_sp_1}             ${ma_hh_KV}
    Kiểm tra hàng hóa đã mapping                                        ${sku_sp_1}             ${ma_hh_KV}
    # Update mã hàng ${ma_hh_KV} thành ${sku_sp_2} trùng với hàng hóa trên sàn Sendo
    Lấy thông tin cấu hình thiết lập                                    sendo
    Tùy chỉnh đồng bộ mapping hàng hóa                                  sendo                    auto_mapping_product=${True}
    Cập nhật mã hàng hóa qua API                                        ${ma_hh_KV}         pro     ${sku_sp_2}     # SAU key này mã hh bị đổi từ  ${ma_hh_KV} -> ${sku_sp_2}
    # Tự động xóa mapping hàng hóa A1 với hàng C1, và mapping A1 với C1
    Kiểm tra hàng hóa đã tự động xóa mapping                            ${sku_sp_1}         ${sku_sp_2}
    Kiểm tra hàng hóa đã tự động mapping qua API                        ${sku_sp_2}         ${sku_sp_2}
    #  Đồng bộ tồn kho lên sàn
    Lấy thông tin tồn kho hh KV                                         ${sku_sp_2}
    Lấy item id của sản phẩm                                            ${sendo_shop}       ${sku_sp_2}
    Kiểm tra đồng bộ tồn kho trên Sendo thông qua API                   ${item_id}          ${ton_kho}
    [Teardown]     run keywords     Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi            sendo                    auto_delete_mapping_product=${False}
        ...            AND    run keyword and ignore error      Delete product thr API                    ${sku_sp_2}

*** Keywords ***
Kiểm tra số lượng hàng trước đồng bộ
    [Arguments]     ${sku_sp_san}     ${unexpect_inven}
    ${resp}  API GET thông tin hàng hóa trên sàn Sendo    ${sendo_shop}   ${sku_sp_san}
    ${item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    ${response}     Get item information via sendo api     ${item_id}[0]
    ${ton}   set variable     ${response.json()['result']['stock_quantity']}
    should not be equal as strings      ${ton}     ${unexpect_inven}

Kiểm tra hàng hóa đã tự động xóa mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${retry_1}         evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}        ${sku_sp_san}
        ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":""
        exit for loop if    ${check}
        run keyword if     '${check}'=='False'    sleep   ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Hàng hóa chưa ${sku_sp_san} tự động xóa mapping với ${ma_hh_kv}
    END

Tạo đơn đặt hàng MHBH
    [Arguments]      ${ma_hh_kv}    ${so_luong}
    ${order_code}    API tạo đơn đặt hàng tại màn hình bán hàng live    0145789545    ${ma_hh_kv}    ${so_luong}
    set test variable     ${order_code}     ${order_code}

Kiểm tra hàng combo đã được tạo
    [Arguments]     ${ma_hh_combo}    ${ten_hh_combo}     ${ma_hh_combo1}    ${ma_hh_combo2}    ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ten_hh_combo}
    run keyword if    '${get_pr_id_1}'=='0'    Add combo    ${ma_hh_combo}     ${ten_hh_combo}    ${nhom_hh}    100000    ${ma_hh_combo1}    50    ${ma_hh_combo2}    30

Kiểm tra HH dịch vụ đã được tạo
    [Arguments]     ${ma_hh_service}    ${ten_hh_service}         ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_service}
    run keyword if    '${get_pr_id_1}'=='0'    add service     ${ma_hh_service}    ${ten_hh_service}    ${nhom_hh}    100000    50000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Sendo bằng sản phẩm trên sàn       ${sendo_shop}    ${sku_sp_san}

Kiểm tra không đồng bộ tồn KV lên sàn
    [Documentation]     thời gian kiểm tra khoảng 75s
    [Arguments]         ${ma_hh_kv}      ${sku_sp_san}    ${branch_name}=default
    ${inven_0}    Lấy thông tin tồn kho của sp trên sàn Sendo    ${sku_sp_san}
    FOR    ${i}    IN RANGE     ${retry}
        ${ton_sp_san}     Lấy thông tin tồn kho của sp trên sàn sendo     ${sku_sp_san}
        Lấy thông tin tồn kho hh KV    ${ma_hh_kv}    ${branch_name}
        ${check}    run keyword and return status    should not be equal as strings     ${ton_kho}    ${ton_sp_san}
        run keyword if     '${check}'=='False'    fail    vẫn đồng bộ tồn lên sàn ${ton_kho}=${ton_sp_san}
        run keyword if     '${check}'=='True'       Sleep    ${retry_interval}
        should be equal as strings      ${inven_0}    ${ton_sp_san}
        exit for loop if      '${i}'=='3'
    END

Lấy item id của sản phẩm
    [Arguments]    ${sendo_shop}   ${ma_hh_san}
    ${resp}  api_sendo.API GET thông tin hàng hóa trên sàn Sendo    ${sendo_shop}   ${ma_hh_san}
    ${item_id}    get value from json     ${resp.json()}    $.Data..ItemId
    set test variable    ${item_id}     ${item_id}[0]

Kiểm tra đồng bộ giá trên Sendo thông qua API
    [Arguments]     ${item_id}    ${gia_moi}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via sendo api     ${item_id}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['price']}  ${gia_moi}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers  ${response.json()['result']['price']}  ${gia_moi}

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

Kiểm tra hàng hóa đã tự động mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Sendo           ${sendo_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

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
    ...     Quận Hoàn Kiếm     phường Trần Hưng Đạo      0145789635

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

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Thay đổi tồn của sản phẩm combo
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      combo  ${ma_sp_kv}  none  none   ${ton_moi}

Kiểm tra đồng bộ tồn kho trên Sendo thông qua API
    [Arguments]     ${item_id}=${item_id}    ${ton}=${ton_moi}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${response}     Get item information via Sendo api     ${item_id}
        log    ${response.json()}
        ${result}    ${return}  run keyword and ignore error    should be equal as numbers     ${response.json()['result']['stock_quantity']}   ${ton}
        exit for loop if    '${result}'=='PASS'
    END
    run keyword if    '${result}'=='FAIL'   should be equal as numbers    ${response.json()['result']['stock_quantity']}   ${ton}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_sendo}      ${ma_sp_kv}
    Run keyword and ignore error           wait until keyword succeeds    2x    5s      Delete product mapping Sendo thr API            ${sendo_shop}   ${ma_sku_sendo}
    Mapping product with sendo thr API     ${sendo_shop}   ${ma_sku_sendo}  ${ma_sp_kv}

Kiểm tra đồng bộ tồn kho trên Sendo theo công thức tồn kho trừ đặt hàng
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${ton_tru_dat}    set variable if    ${ton_tru_dat}<0   0   ${ton_tru_dat}
    ${item_id}  Get item id in Sendo by product code thr API    ${sendo_shop}   ${ma_sp_kv_dong_bo_ton}
    ${response}     Get item information via sendo api     ${item_id}
    log    ${response.json()['result']['stock_quantity']}
    should be equal as numbers         ${response.json()['result']['stock_quantity']}     ${ton_tru_dat}

Lấy thông tin tồn kho hh KV
     [Arguments]     ${ma_hh_kv}      ${branch_name}=default
     ${ton_kho}            Lấy thông tin tồn kho hh KV qua API       ${ma_hh_kv}    branch_name=${branch_name}
     set test variable     ${ton_kho}       ${ton_kho}

Lấy thông tin khách hàng đặt hh KV
     [Arguments]     ${ma_hh_kv}
     ${KH_dat}             Lấy thông tin khách hàng đặt qua API     ${ma_hh_kv}
     set test variable     ${KH_dat}        ${KH_dat}