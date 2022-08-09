*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/api_lich_su_thao_tac.robot
Resource    ../../../../../Common/Lib/common_keywords.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
#Resource    ../../../../Omni_Channel/Lazada/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_lazada}     AUTOinventoryCaseLazada
${ten_sp_kv}         AUTOinventoryCaseLazada
${ten_sp_lazada}     AUTOinventoryCaseLazada
${ma_sp_kv}          AUTOinventoryCaseLazada
###KOL-10269####
${ma_sp_kv_10269}           AUTOLazadaMapping
${ma_sp_kv1_10269}          AUTOLazadaMapping1
${ten_sp_kv}          AUTO mapping Lazada
${ten_nhom}           auto_test

*** Test Cases ***
[Lazada] Đồng bộ tồn kho trên Lazada
    [Tags]   KOL-1625    lazada     quick     smoke  system  live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ tồn                             lazada
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API        ${ma_sku_lazada}     ${ton_moi}

[Lazada] Kiểm tra đồng bộ tồn kho LZD sau khi thực hiện liên kết hàng hóa
    [Tags]   KOL-10265    lazada     quick      system  live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                  ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                             lazada
    Bật đồng bộ tồn                                              lazada
    Lấy item id của sản phẩm                                     ${lazada_shop}   ${ten_sp_kv}
    Mapping hàng hóa trên sàn                                    ${ma_sku_lazada}  ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                                  ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API           ${ma_sku_lazada}    ${ton_kho}

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10267    lazada     quick     system  live    dev   api    inventory
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
   Lấy thông tin cấu hình thiết lập            lazada
   Bật đồng bộ tồn                             lazada       2
   Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
   Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
   Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
   Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
   Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]     KOL-10269    lazada     quick      system  live    dev   api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa A1 đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng A1 thành B1 cũng trùng với hàng hóa trên sàn LZD
       ...            Expected Result: Tự động xóa mapping hàng hóa A1 với hàng A1 và mapping với hàng A2 . Đồng bộ tồn kho lên sàn
    Lấy thông tin cấu hình thiết lập                                            lazada
    Bật đồng bộ tồn                                                             lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                          Lazada           auto_mapping_product=${True}
    Xoá hàng hoá KV qua API                                                     ${ma_sp_kv_10269}
    Tạo hàng hoá KV trên trang Danh mục qua API                                 ${ma_sp_kv_10269}      ${ma_sp_kv_10269}    ${ten_nhom}     10000      5000      10
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              ${ma_sp_kv_10269}      ${ma_sp_kv_10269}
    Lấy thông tin cấu hình thiết lập                                            lazada
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi                    lazada         auto_delete_mapping_product=${True}
    Xoá hàng hoá KV qua API                                                     ${ma_sp_kv1_10269}
    Cập nhật mã hàng hóa qua API                                                ${ma_sp_kv_10269}     pro      ${ma_sp_kv1_10269}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              ${ma_sp_kv1_10269}      ${ma_sp_kv1_10269}
    Lấy thông tin tồn kho hh KV                                                 ${ma_sp_kv1_10269}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API                          ${ma_sp_kv1_10269}      ${ton_kho}
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi                    lazada         auto_delete_mapping_product=${False}

[Lazada] Kiểm tra đồng bộ tồn kho với hàng dịch vụ
    [Documentation]     1: Hàng hóa mã B1 là hàng dịch vụ  trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng dịch vụ             -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10271    lazada     quick      system  live    dev   api    inventory
<<<<<<< HEAD
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            1039720
    Kiểm tra HH dịch vụ đã được tạo                                             1039720         LAZADA đồng bộ tồn kho với hàng dịch vụ 10271
    Lấy thông tin cấu hình thiết lập                                            lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                          lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping                                                1039720                 1039720
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác                             Đồng bộ thông tin giá bán hàng hóa: Lazada shop: huyenbeory@gmail.com, Bảng giá bán:
    ...                                                                         Bảng giá khuyến mãi: Bảng giá chung - 1039720 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                       1039720       1039720
=======
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        1039720
    Kiểm tra HH dịch vụ đã được tạo                                         1039720     LAZADA đồng bộ tồn kho với hàng dịch vụ 10271
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping                                            1039720    1039720
    Kiểm tra nội dung lịch sử thao tác 1                                    Không đồng bộ - 1039720 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                   1039720       1039720
>>>>>>> develop

[Lazada] Kiểm tra đồng bộ tồn kho với hàng Combo
    [Documentation]     1: 1: Hàng hóa mã A1 là hàng combo trên KV
    ...                 2: Liên kết hàng hóa với hàng trùng mã trên sàn             3: Kiểm tra đồng bộ tồn kho hàng hóa
    ...                 -không đồng bộ tồn kho lên sàn với hàng combo            -Không có lịch sử thao tác đồng bộ
    [Tags]     KOL-10270    lazada     quick      system  live    dev   api    inventory
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                        combo10270
<<<<<<< HEAD
    Kiểm tra hàng hóa KV đã được tạo                                        TP01macombo10270                hàng thành phần 01 combo10270
    Kiểm tra hàng hóa KV đã được tạo                                        TP02macombo10270                hàng thành phần 02 combo10270
    Lấy thông tin cấu hình thiết lập                                        lazada
    Kiểm tra hàng combo đã được tạo                                         combo10270                      KT Đồng bộ tồn kho lzd combo10270       TP01macombo10270        TP02macombo10270
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping                                            combo10270          combo10270
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác                         Đồng bộ thông tin giá bán hàng hóa: Lazada shop: huyenbeory@gmail.com, Bảng giá bán:
    ...                                                                     Bảng giá khuyến mãi: Bảng giá chung - combo10270 thành công: Giá bán: 100,000
    Kiểm tra không đồng bộ tồn KV lên sàn                                   combo10270                      combo10270
=======
    Kiểm tra hàng hóa KV đã được tạo                                        TP01macombo10270        hàng thành phần 01 combo10270      ton=88
    Kiểm tra hàng hóa KV đã được tạo                                        TP02macombo10270        hàng thành phần 02 combo10270      ton=98
    Lấy thông tin cấu hình thiết lập                                        lazada
    Kiểm tra hàng combo đã được tạo                                         combo10270      KT Đồng bộ tồn kho lzd combo10270     TP01macombo10270      TP02macombo10270
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping                                            combo10270    combo10270
    Kiểm tra không đồng bộ tồn KV lên sàn                                   combo10270      combo10270
#    Kiểm tra lịch sử thao tác không có nội dung đồng bộ    Đồng bộ thông tin số lượng hàng hóa sẵn bán: Shopee shop: ${shopee_shop}
#     ...    Số lượng sẵn bán: = Tồn kho - ${SKU_ma_hh_san_KV} thành công

>>>>>>> develop
*** Keywords ***
Kiểm tra hàng combo đã được tạo
    [Arguments]     ${ma_hh_combo}    ${ten_hh_combo}     ${ma_hh_combo1}    ${ma_hh_combo2}    ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_combo}
    run keyword if    '${get_pr_id_1}'=='0'    Add combo    ${ma_hh_combo}     ${ten_hh_combo}    ${nhom_hh}    100000    ${ma_hh_combo1}    50    ${ma_hh_combo2}    30

Kiểm tra nội dung đồng bộ trên lịch sử thao tác
    [Arguments]    @{noi_dung}
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Kiểm tra nội dung lịch sử thao tác     @{noi_dung}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if          '${i}'=='3'    FAIL     Lịch sử thao tác không có nội dung
    END

Kiểm tra không đồng bộ tồn KV lên sàn
    [Documentation]     thời gian kiểm tra khoảng 75s
    [Arguments]         ${ma_hh_kv}      ${sku_sp_san}
    ${inven_0}    Lấy thông tin tồn kho của sp trên sàn lazada     ${sku_sp_san}
    FOR    ${i}    IN RANGE     ${retry}
        ${ton_sp_san}     Lấy thông tin tồn kho của sp trên sàn lazada     ${sku_sp_san}
        Lấy thông tin tồn kho hh KV    ${ma_hh_kv}
        ${check}    run keyword and return status    should not be equal as strings     ${ton_kho}    ${ton_sp_san}
        run keyword if     '${check}'=='False'    fail    vẫn đồng bộ tồn lên sàn ${ton_kho}=${ton_sp_san}
        run keyword if     '${check}'=='True'       Sleep    ${retry_interval}
        should be equal as strings      ${inven_0}    ${ton_sp_san}
        exit for loop if      '${i}'=='3'
    END

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${sku_sp_san}    ${ma_hh_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada          ${lazada_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra HH dịch vụ đã được tạo
    [Arguments]     ${ma_hh_service}    ${ten_hh_service}         ${nhom_hh}=auto_test
    ${get_pr_id_1}    Get product ID    ${ma_hh_service}
    run keyword if    '${get_pr_id_1}'=='0'    add service     ${ma_hh_service}    ${ten_hh_service}    ${ten_nhom}    100000    50000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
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
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    set test variable    ${item_sku}            ${item_sku}
    [Return]    ${item_id}     ${item_sku}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    [Arguments]     ${item_id}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada     ${item_id}    ${ton}

Kiểm tra đồng bộ tồn kho trên Lazada
    [Arguments]     ${item_id}    ${ton}
    ${item_id}  ${parent_item_id}   Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}    ${item_id}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton}

Kiểm tra đồng bộ giá trên Lazada thông qua API
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Lazada

Kiểm tra đồng bộ giá trên Lazada
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng
  # [Arguments]       ${item_id}=${ma_sku_lazada}
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${item_id}  ${parent_item_id}   Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}   ${ma_sp_kv}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    Log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_tru_dat}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada            ${lazada_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    wait until keyword succeeds    ${retry}x     ${retry_interval}         should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

