*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Library     ../../../../../Common/Lib/number.py
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_tiki}              AUTOinventoryCaseTiki
${ten_sp_kv}                AUTOinventoryCaseTiki
${ma_sp_kv}                 AUTOinventoryCaseTiki
*** Test Cases ***
[Tiki] Đồng bộ tồn kho trên Tiki
    [Tags]    KOL-1631    tiki    smoke   system   live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng bộ tồn                                                 tiki
    Mapping hàng hóa trên sàn                                       ${ma_sku_tiki}  ${ma_sp_kv}
    Lấy item id của sản phẩm                                        ${tiki_shop}   ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                                       ${ma_sp_kv}
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin số lượng hàng hóa sẵn bán: Tiki shop: ${tiki_shop}
    ...                                                                         Số lượng sẵn bán: = Tồn kho - ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API                ${ma_sku_tiki}     ${ton_moi}

[Tiki] Kiểm tra đồng bộ tồn kho Tiki sau khi thực hiện liên kết hàng hóa
    [Tags]    KOL-10282   tiki      system   live    dev   api    inventory
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng bộ tồn                                                 tiki
    Mapping hàng hóa trên sàn                                       ${ma_sku_tiki}   ${ma_sp_kv}
    Lấy item id của sản phẩm                                        ${tiki_shop}     ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                                     ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API                ${ma_sku_tiki}   ${ton_kho}

[Tiki] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
    [Tags]   KOL-10284    tiki    system    live   api    inventory    #dev
    [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
    Tạo đơn đặt hàng MHBH                                           ${ma_sp_kv}         3
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng bộ tồn                                                 tiki                2
    Lấy item id của sản phẩm                                        ${tiki_shop}        ${ma_sp_kv}
    Mapping hàng hóa trên sàn                                       ${ma_sku_tiki}      ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                                     ${ma_sp_kv}
    Lấy thông tin khách hàng đặt hh KV                              ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng
    [Teardown]     run keyword and ignore error     Delete order frm Order code     ${order_code}

[Tiki] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]   KOL-10286   tiki    system    live    dev   api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa A1 đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng A1 thành B1 cũng trùng với hàng hóa trên sàn TIKI
       ...             Expected Result: Tự động xóa mapping hàng hóa A1 với hàng A1 và mapping với hàng A2 . Đồng bộ tồn kho lên sàn
    [Setup]     Run keywords    run keyword and ignore error    Delete product thr API    AT2044themHH022222    AND     run keyword and ignore error    Delete product thr API     TIKI1101
    Tạo biến hàng hóa sàn và KV                                         SPKV020             KOL10286xlkhhTIKI         KOL-110286 tiki đồng bộ tồn khi thay đổi sku
                                                                        ...                 ten_bien_sku=sku_sp_1     ten_sp_san=ten_hh_san_1
    Tạo biến hàng hóa sàn và KV                                         TIKI1101            KOL10286xlkhhTIKI         KOL-110286 tiki đồng bộ tồn khi thay đổi sku
                                                                        ...                 ten_bien_sku=sku_sp_2     ten_sp_san=ten_hh_san_2
    Kiểm tra hàng hóa KV đã được tạo                                    ${ma_hh_KV}         ${ten_hh_KV}
    Lấy thông tin cấu hình thiết lập                                    tiki
    Bật đồng bộ tồn                                                     tiki
    Lấy thông tin cấu hình thiết lập                                    tiki
    #Bật tự động xóa liên kết khi mã hàng thay đổi
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi            tiki                auto_delete_mapping_product=${True}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_1}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_2}
    # st1: Hàng hóa KV   đang liên kết với hàng hóa  trên sàn
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${sku_sp_1}        ${ma_hh_KV}
    Kiểm tra hàng hóa đã mapping                                        ${sku_sp_1}        ${ma_hh_KV}
    # Update mã hàng ${ma_hh_KV} thành ${sku_sp_2} trùng với hàng hóa trên sàn tiki
    Lấy thông tin cấu hình thiết lập                                    tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                                  tiki                auto_mapping_product=${True}
    Cập nhật mã hàng hóa qua API                                        ${ma_hh_KV}         pro     ${sku_sp_2}     # SAU key này mã hh bị đổi từ  ${ma_hh_KV} -> ${sku_sp_2}
    # Tự động xóa mapping hàng hóa A1 với hàng C1, và mapping A1 với C1
    Kiểm tra hàng hóa đã tự động xóa mapping                            ${sku_sp_1}         ${sku_sp_2}
    Kiểm tra hàng hóa đã tự động mapping qua API                        ${sku_sp_2}         ${sku_sp_2}
    #  Đồng bộ tồn kho lên sàn
    Lấy thông tin tồn kho hh KV                                         ${sku_sp_2}
    Lấy item id của sản phẩm                                            ${tiki_shop}       ${sku_sp_2}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API                    ${sku_sp_2}          ${ton_kho}
    [Teardown]     run keywords     Lấy thông tin cấu hình thiết lập                                tiki
    ...            AND              Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiki        auto_delete_mapping_product=${False}
#    ...            AND              Cập nhật mã hàng hóa qua API                                    ${sku_sp_2}      pro     ${ma_hh_KV}    # đổi lại mã hh

[Tiki] Kiểm tra đồng bộ tồn kho với hàng dịch vụ
    [Documentation]     1: Hàng hóa mã B1 là hàng dịch vụ  trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng dịch vụ             -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10288    tiki         system    live    dev   api    inventory
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            mp00938
    Kiểm tra số lượng hàng trước đồng bộ                                        mp00938      0
    Kiểm tra HH dịch vụ đã được tạo                                             mp00938         Tiki đồng bộ tồn kho với hàng dịch vụ 10288
    Lấy thông tin cấu hình thiết lập                                            tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                                          tiki              auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              mp00938                 mp00938
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin giá bán hàng hóa: Tiki shop: ${tiki_shop}
    ...                                                                         Bảng giá bán - MATCAMBIEN thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                       mp00938       mp00938

[Tiki] Kiểm tra đồng bộ tồn kho với hàng Combo
    [Documentation]     1: 1: Hàng hóa mã A1 là hàng combo trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng combo            -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10287    tiki         system    live    dev   api    inventory
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        667567
    Kiểm tra số lượng hàng trước đồng bộ                                    667567     0
    Kiểm tra hàng hóa KV đã được tạo                                        TP01macombo10287                hàng thành phần 01 combo10287
    Kiểm tra hàng hóa KV đã được tạo                                        TP02macombo10287                hàng thành phần 02 combo10287
    Lấy thông tin cấu hình thiết lập                                        tiki
    Kiểm tra hàng combo đã được tạo                                         667567                      KT Đồng bộ tồn kho tiki combo10287       TP01macombo10287        TP02macombo10287
    Tùy chỉnh đồng bộ mapping hàng hóa                                      tiki              auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết          667567         667567
    Kiểm tra Lịch sử đồng bộ                                                Tiki shop: ${tiki_shop}, Bảng giá bán: - 667567 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                   667567              667567

[Tiki] Kiểm tra đồng bộ tồn kho và giá bán khi update hàng hóa tại chi nhánh khác chi nhánh chọn đồng bộ
    [Documentation]     1: Chọn bảng giá đồng bộ : Bảng giá  Tiki  áp  dụng trên toàn chi nhánh  , chi nhánh đồng bộ là : cn1
        ...             2: Hàng hóa A có tồn 10, giá 10k thuộc bảng giá  Tiki đang liên kết với hàng hóa trên sàn
        ...             3: Tại CN2 => Update tồn kho = 11 và giá bán = 12k4: Kiểm tra đồng bộ tồn, giá lên sàn
        ...        expect: -Không đồng bộ tồn kho = 11 lên sàn + không có LSTT đồng bộtồn kho- Đồng bộ giá bán = 12k lên sàn  và có LSTT đồng bộ thành công

    [Tags]     KOL-10289    tiki         system    live    dev   api    inventory

    Tạo biến hàng hóa sàn và KV                         12111800               TikiKOL10289chinhanhA           Hàng hóa KOL-10289 Tiki đồng bộ tồn khác chi nhánh
    Kiểm tra hàng hóa KV đã được tạo                    ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn    ${sku_hh_san}
    Kiểm chi nhánh đã được tạo                          Chi nhánh A
    Lấy thông tin cấu hình thiết lập                    tiki
    Bật đồng bộ giá                                     tiki      0
    Lấy thông tin cấu hình thiết lập                    tiki
    Bật đồng bộ tồn                                     tiki
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki                       ${sku_hh_san}               ${ma_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết               ${sku_hh_san}               ${ma_hh_KV}
    Tạo giá bán ngẫu nhiên
    Update product thr API                              none  	${ma_hh_KV}     none      ${gia_moi}   444      branch_name=Chi nhánh A
    Kiểm tra Lịch sử đồng bộ                            Đồng bộ thông tin giá bán hàng hóa: Tiki shop: ${tiki_shop}, Bảng giá bán: - ${ma_hh_KV} thành công: Giá bán: ${gia_moi_kv}
    Lấy item id của sản phẩm trên tiki                  ${tiki_shop}        ${sku_hh_san}
    Kiểm tra không đồng bộ tồn KV lên sàn               ${ma_hh_KV}         ${sku_hh_san}    branch_name=Chi nhánh A
    Kiểm tra đồng bộ giá trên Tiki thông qua API        ${id_sp_tiki}       ${gia_moi}

*** Keywords ***
Kiểm tra số lượng hàng trước đồng bộ
    [Arguments]     ${sku_sp_san}     ${unexpect_inven}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki    ${tiki_shop}    ${sku_sp_san}
    ${item_id}    get value from json     ${resp.json()}     $.Data..ItemId
    ${response}     Get item information via tiki api           ${item_id}[0]
    ${ton}   set variable    ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
    should not be equal as strings      ${ton}     ${unexpect_inven}

Kiểm tra hàng hóa đã tự động mapping qua API
    [Arguments]    ${sku_sp_san}     ${ma_hh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${sku_sp_san}    ${ma_hh_kv}

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki           ${tiki_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hàng hóa đã tự động xóa mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${retry_1}         evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    API GET thông tin hàng hóa trên sàn Tiki          ${tiki_shop}        ${sku_sp_san}
        ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":""
        exit for loop if    ${check}
        run keyword if     '${check}'=='False'    sleep   ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Hàng hóa chưa ${sku_sp_san} tự động xóa mapping với ${ma_hh_kv}
    END

Tạo đơn đặt hàng MHBH
    [Arguments]      ${ma_hh_kv}    ${so_luong}
    ${order_code}    API tạo đơn đặt hàng tại màn hình bán hàng live    0145789545    ${ma_hh_kv}    ${so_luong}
    set test variable     ${order_code}     ${order_code}

Lấy item id của sản phẩm trên tiki
    [Arguments]    ${tiki_shop}   ${ma_sku_tiki}
    ${id_sp_tiki}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sku_tiki}
    set test variable    ${id_sp_tiki}      ${id_sp_tiki}

Kiểm tra đồng bộ giá trên Tiki thông qua API
    [Arguments]   ${item_id}       ${gia_moi}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Tiki      ${item_id}       ${gia_moi}

Kiểm tra đồng bộ giá trên Tiki
    [Arguments]     ${sku_hh_san}       ${gia_moi}
    ${response}     Get item information via tiki api     ${sku_hh_san}
    should be equal as numbers     ${response.json()['price']}    ${gia_moi}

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
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki    ${tiki_shop}    ${sku_hh_san}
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
    [Arguments]         ${ma_hh_kv}      ${sku_sp_san}    ${branch_name}=default
    ${ton_sp_san_truoc}    Lấy thông tin tồn kho của sp trên sàn Tiki     ${sku_sp_san}
    sleep    1m
    ${ton_sp_san_sau}     Lấy thông tin tồn kho của sp trên sàn Tiki     ${sku_sp_san}
    Lấy thông tin tồn kho hh KV    ${ma_hh_kv}    ${branch_name}
    ${check}    run keyword and return status    should not be equal as strings     ${ton_kho}    ${ton_sp_san_sau}
    run keyword if     '${check}'=='False'    fail    vẫn đồng bộ tồn lên sàn ${ton_kho}=${ton_sp_san_sau}
    should be equal as strings      ${ton_sp_san_truoc}    ${ton_sp_san_sau}

Kiểm tra HH dịch vụ đã được tạo
    [Arguments]     ${ma_hh_service}    ${ten_hh_service}         ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_service}
    run keyword if    '${get_pr_id_1}'=='0'    add service     ${ma_hh_service}    ${ten_hh_service}    ${nhom_hh}    100000    50000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Tiki           ${tiki_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Tiki bằng sản phẩm trên sàn       ${tiki_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiki
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_tiki}      ${ma_sp_kv}
    run keyword and ignore error        wait until keyword succeeds    2x    5s      Xóa mapping HH Tiki bằng sản phẩm trên sàn         ${tiki_shop}    ${ma_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki                  ${ma_sku_tiki}          ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   123456789
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${tiki_shop}   ${ma_sp_kv}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}

Kiểm tra đồng bộ tồn kho trên Tiki thông qua API
    [Arguments]     ${item_id}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Tiki       ${item_id}    ${ton}

Kiểm tra đồng bộ tồn kho trên Tiki
    [Arguments]     ${ma_sku_tiki}     ${ton}
    ${resp}    api get thông tin hàng hóa trên sàn tiki      ${tiki_shop}    ${ma_sku_tiki}
    ${item_id}      Get Value From Json    ${resp.json()}    $..Data[?(@.ItemSku=='${ma_sku_tiki}')].ItemId
    ${item_id}     set variable if     ${item_id}     ${item_id}[0]     0
    run keyword if     '${item_id}'=='0'    Không tìm được item id bằng mã hh KV ${ma_sku_tiki}, Kiểm tra lại kết nối hàng hóa ${ma_sku_tiki}
    ${response}     Get item information via Tiki api           ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}   ${ton}

Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng
    wait until keyword succeeds    ${retry}x    ${retry_interval}   Kiểm tra đồng bộ tồn kho trên tiki theo công thức

Kiểm tra đồng bộ tồn kho trên tiki theo công thức
   ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
   ${ton_tru_dat}   set variable if    ${ton_tru_dat}<0     0   ${ton_tru_dat}
   ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
   ${response}     Get item information via tiki api           ${item_id}
   log     ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
   should be equal as numbers    ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}     ${ton_tru_dat}

Kiểm tra hh KV đã liên kết với sàn
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki                        ${tiki_shop}       ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    wait until keyword succeeds    ${retry}x   ${retry_interval}        Kiểm tra hh KV đã liên kết với sàn      ${sku_sp_san}    ${ma_hh_KV}

Lấy thông tin tồn kho hh KV
     [Arguments]     ${ma_hh_kv}      ${branch_name}=default
     ${ton_kho}            Lấy thông tin tồn kho hh KV qua API       ${ma_hh_kv}    branch_name=${branch_name}
     set test variable     ${ton_kho}       ${ton_kho}

Lấy thông tin khách hàng đặt hh KV
     [Arguments]     ${ma_hh_kv}
     ${KH_dat}             Lấy thông tin khách hàng đặt qua API     ${ma_hh_kv}
     set test variable     ${KH_dat}        ${KH_dat}