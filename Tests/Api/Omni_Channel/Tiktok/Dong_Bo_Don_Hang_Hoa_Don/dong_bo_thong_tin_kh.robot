*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_tiktok.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup  Login qua API
*** Variables ***
&{trang_thai_dh_dic}            1=Phiếu tạm  2=Đang giao hàng  3=Hoàn thành  4=Đã hủy
&{trang_thai_giao_dic}          1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công  4=Đang chuyển hoàn  5=Đã chuyển hoàn  6=Đã hủy  7=Đang lấy hàng  9=Đã lấy hàng
@{ma_sp_kv}                     dongbothongtinkhtiktokshop
@{ten_sp_kv}                    dongbothongtinkhtiktokshop123
@{ma_sku_sp_san}                dongbothongtinkhtiktokshophhthuong

@{ma_Sku_sp_san_2}              dongbothongtinkhtiktokshop2
@{ma_sp_kv_2}                   dongbothongtinkhtiktokshophhthuong2
@{ten_sp_kv_2}                  dongbothongtinkhtiktokshophhthuong2
@{ma_sp_kv_2_lodate}            dongbothongtinkhtiktokshophhlodate
@{ten_sp_kv_2_lodate}           dongbothongtinkhtiktokshophhlodate

*** Test Cases ***
Check đồng bộ khách hàng khi Off tính năng đồng bộ khách hàng TTS
    [Tags]    KOL-20288    order    tiktok    api   system   dev
    Kiểm tra hàng hóa KV đã được tạo                                           ${ma_sp_kv[0]}     ${ten_sp_kv[0]}
    Lấy thông tin cấu hình thiết lập                                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                                   tiktok
    Đồng bộ thông tin khách hàng                                               TiktokShop         ${False}
    Mapping hàng hóa trên sàn                                                  ${tiktok_shop}     ${ma_sku_sp_san[0]}    ${ma_sp_kv[0]}
    Tạo đơn đặt hàng tiktok                                                    ${ma_sku_sp_san}   ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                                        ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng và khách hàng sau khi tắt thông tin KH         ${ma_dh_kv}

Đồng bộ khách hàng khi thông tin khách hàng bị mã hóa. ON tính năng đồng bộ khách hàng TTS . Đơn đồng bộ đơn lỗi ( Tắt tính năng quản lý khách hàng theo chi nhánh)
    [Tags]    KOL-20289    order    tiktok    api   system   dev    smoke
    Thay đổi config trong thiết lập cửa hàng                                   ManagerCustomerByBranch      ${False}
    Kiểm tra hàng hóa lodate KV đã được tạo                                    ${ma_sp_kv_2_lodate[0]}      ${ten_sp_kv_2_lodate[0]}
    Lấy thông tin cấu hình thiết lập                                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                                   tiktok
    Đồng bộ thông tin khách hàng                                               TiktokShop                   ${True}
    Thay đổi tồn của sản phẩm                                                  ${ma_sp_kv[0]}               0
    Xóa mapping hàng hóa tiktok                                                ${tiktok_shop}               ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2_lodate[0]}
    Tạo đơn đặt hàng tiktok có thông tin KH                                    ${ma_Sku_sp_san_2}           ${tiktok_shop}
    Kiểm tra đơn hàng trong danh sách lỗi                                      ${ma_dh_kv}
    Mapping hàng hóa trên sàn                                                  ${tiktok_shop}               ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2_lodate[0]}
    Đồng bộ lại đơn hàng lỗi                                                   ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                                        ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng và khách hàng sau khi bật thông tin KH         ${ma_dh_kv}

Check tạo thông tin khách hàng khi kv đã tồn tại buyerid
    [Tags]    KOL-20292    order    tiktok    api   system   dev
    Kiểm tra hàng hóa KV đã được tạo                                           ${ma_sp_kv[0]}     ${ten_sp_kv[0]}
    Lấy thông tin cấu hình thiết lập                                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                                   tiktok
    Đồng bộ thông tin khách hàng                                               TiktokShop         ${True}
    Mapping hàng hóa trên sàn                                                  ${tiktok_shop}     ${ma_sku_sp_san[0]}    ${ma_sp_kv[0]}
    Tạo đơn đặt hàng tiktok có thông tin KH                                    ${ma_sku_sp_san}   ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                                        ${ma_dh_kv}
    Tạo đơn đặt hàng tiktok có thông tin buyer_id                              ${ma_sku_sp_san}   ${tiktok_shop}    ${buyer_id}
    Chờ đến khi đơn hàng tạo thành công                                        ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng và khách hàng sau khi bật thông tin KH         ${ma_dh_kv}
    Kiểm tra không tạo mới khách hàng                                          ${ma_dh_kv}

Đồng bộ khách hàng khi thông tin khách hàng bị mã hóa. ON tính năng đồng bộ khách hàng TTS + Đơn đồng bộ đặt hàng + Bật tính năng quản lý khách hàng theo chi nhánh
    [Tags]    KOL-20295    order    tiktok    api   system   dev
    Kiểm tra hàng hóa KV đã được tạo                                           ${ma_sp_kv[0]}               ${ten_sp_kv[0]}
    Thay đổi config trong thiết lập cửa hàng                                   ManagerCustomerByBranch      ${True}
    Lấy thông tin cấu hình thiết lập                                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                                   tiktok
    Đồng bộ thông tin khách hàng                                               TiktokShop                   ${True}
    Mapping hàng hóa trên sàn                                                  ${tiktok_shop}               ${ma_sku_sp_san[0]}    ${ma_sp_kv[0]}
    Tạo đơn đặt hàng tiktok có thông tin KH                                    ${ma_Sku_sp_san}             ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                                        ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng và khách hàng theo chi nhánh sau khi bật thông tin KH         ${ma_dh_kv}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Tạo đơn hàng trả hàng hoàn tiền sàn Tiktok
    [Arguments]     ${order_id}    ${reverse_status_value}      ${input_tiktok}=${tiktok_shop}       ${reverse_type}=2     #    reverse_status_value đƠN Hủy về tab chưa xử lý, có hiện button đồng ý, từ chối hủy đơn trên tab đơn hủy
    ${reverse_order_id}    Tạo - sửa đơn trả hàng hoàn tiền tiktok     ${order_id}    ${reverse_status_value}      ${input_tiktok}       ${reverse_type}
    set test variable     ${reverse_order_id}    ${reverse_order_id}
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Xóa mapping hàng hóa tiktok
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}

Tạo đơn đặt hàng tiktok
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Tạo đơn đặt hàng tiktok có thông tin KH
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${buyer_id}     catenate        ${rand_num}
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${get_order_id}      Tạo đơn đặt hàng tiktok với thông tin khách hàng        ${list_sku_san_pham}    ${input_tiktok}    ${ten_kh}   ${dia_chi}  ${thanh_pho}    ${khu_vuc}  ${phuong_xa}    ${dien_thoai}   ${buyer_id}
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable         ${order_id}           ${get_order_id}
    set test variable         ${ma_dh_kv}           ${ma_dh_kv}
    set test variable         ${ma_hd_kv}           ${ma_hd_kv}
    set test variable         ${buyer_id}           ${buyer_id}
    set test variable         ${buyer_id_branch}    ${buyer_id}_${BRANCH_ID}
    set test variable         ${ten_kh}             ${ten_kh}
    set test variable         ${dia_chi}            ${dia_chi}
    set test variable         ${thanh_pho}          ${thanh_pho}
    set test variable         ${khu_vuc}            ${khu_vuc}
    set test variable         ${phuong_xa}          ${phuong_xa}
    set test variable         ${dien_thoai}         ${dien_thoai}

Tạo đơn đặt hàng tiktok có thông tin buyer_id
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}   ${buyer_id}
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${get_order_id}      Tạo đơn đặt hàng tiktok với thông tin khách hàng        ${list_sku_san_pham}    ${input_tiktok}    ${ten_kh}   ${dia_chi}  ${thanh_pho}    ${khu_vuc}  ${phuong_xa}    ${dien_thoai}   ${buyer_id}
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable         ${order_id}          ${get_order_id}
    set test variable         ${ma_dh_kv}          ${ma_dh_kv}
    set test variable         ${ma_hd_kv}          ${ma_hd_kv}

Tạo đơn đặt hàng tiktok với payment info
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${get_order_id}     Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}    ${input_tiktok}    sub_total=${sub_total}   platform_discount=${platform_discount}   shipping_fee_seller_discount=${shipping_fee_seller_discount}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}                         ${get_order_id}
    set test variable   ${ma_dh_kv}                         ${ma_dh_kv}
    set test variable   ${ma_hd_kv}                         ${ma_hd_kv}
    set test variable   ${sub_total}                        ${sub_total}
    set test variable   ${platform_discount}                ${platform_discount}
    set test variable   ${shipping_fee_seller_discount}     ${shipping_fee_seller_discount}

Tạo order settlements cho đơn tiktok đã tạo
    [Arguments]    ${order_id}      ${tiktok_shop}      ${payment_fee}=100   ${platform_commission}=100    ${flat_fee}=100     ${sales_fee}=100    ${affiliate_commission}=100    ${vat}=100   ${shipping_fee_adjustment}=100  ${shipping_fee}=100    ${settlement_amount}=100
    Tạo order settlements cho đơn tiktok                ${order_id}      ${tiktok_shop}     payment_fee=${payment_fee}    platform_commission=${platform_commission}    flat_fee=${flat_fee}   sales_fee=${sales_fee}  affiliate_commission=${affiliate_commission}   vat=${vat}    shipping_fee_adjustment=${shipping_fee_adjustment}    shipping_fee=${shipping_fee}   settlement_amount=${settlement_amount}
    set test variable   ${payment_fee}                  ${payment_fee}
    set test variable   ${platform_commission}          ${platform_commission}
    set test variable   ${flat_fee}                     ${flat_fee}
    set test variable   ${sales_fee}                    ${sales_fee}
    set test variable   ${affiliate_commission}         ${affiliate_commission}
    set test variable   ${vat}                          ${vat}
    set test variable   ${shipping_fee_adjustment}      ${shipping_fee_adjustment}
    set test variable   ${shipping_fee}                 ${shipping_fee}
    set test variable   ${settlement_amount}            ${settlement_amount}

Tạo đơn đặt hàng tiktok với trạng thái UNPAID
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}    payment_method=UNPAID    order_status=100
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Cập nhật đơn hàng thành hóa đơn
    [Arguments]      ${list_sku_san_pham}      ${input_tiktok}       ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API         ${list_sku_san_pham}      ${input_tiktok}      ${order_id}
    Call webhook tiktok      ${order_id}         ${input_tiktok}

Kiểm tra đơn hàng chưa đồng bộ về
    [Arguments]    ${ma_dh_kv}
    sleep    30s
    ${order_id}    run keyword and ignore error    Lấy ID đơn đặt hàng     ${ma_dh_kv}
    should contain    ${order_id}      FAIL

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

Kiểm tra trạng thái đơn hàng
    [Arguments]     ${ma_dh_kv}      ${trang_thai}
#    ${get_trang_thai}   get from dictionary     ${trang_thai_dh_dic}      ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}     Assert values by status    ${ma_dh_kv}     ${trang_thai}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    ${get_trang_thai}   convert to string        ${get_trang_thai[0]}
    ${get_trang_thai}   get from dictionary      ${trang_thai_giao_dic}      ${get_trang_thai}
    should be equal as strings    ${get_trangthai}      ${trang_thai_van_don}
    should be equal as strings    ${trang_thai}         ${response.json()['StatusValue']}

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}    ${ton_moi}=100
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      pro     ${ma_sp_kv}     none     none   ${ton_moi}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn hàng lỗi   ${ma_dh_kv}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi    ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Cập nhật hàng hóa theo API
    [Arguments]     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}=default     ${ban_truc_tiep}=true
    Update product thr API     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}     ${ban_truc_tiep}

Kiểm tra thông tin giao hàng
    [Arguments]      ${ma_dh}     ${expect_key}    @{msg_check}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh}     ${expect_key}     @{msg_check}

Kiểm tra thông tin đơn hàng và khách hàng sau khi tắt thông tin KH
    [Arguments]     ${ma_dh}
    ${res}     Lấy thông tin đơn đặt hàng           ${ma_dh}
    Should not have value in json                   ${res.json()}      $.Customer
    ${res}     Lấy thông tin khách hàng theo sđt    ${res.json()['DeliveryDetail']['ContactNumber']}
    should be equal as numbers                      ${res.json()['Total']}      0

Kiểm tra thông tin đơn hàng và khách hàng sau khi bật thông tin KH
    [Arguments]     ${ma_dh}
    ${res}     Lấy thông tin đơn đặt hàng           ${ma_dh}
    Should have value in json                  ${res.json()}    $.Customer
    ${res}     Lấy thông tin khách hàng theo sđt    ${res.json()['Customer']['ContactNumber']}
    ${cus_name}         get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id}")].Name
    ${cus_contact}      get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id}")].ContactNumber
    ${cus_address}      get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id}")].Address
    should be equal as strings      ${cus_name[0]}         ${ten_kh}
    should be equal as strings      ${cus_contact[0]}      ${dien_thoai}
    should be equal as strings      ${cus_address[0]}      ${dia_chi}

Kiểm tra thông tin đơn hàng và khách hàng theo chi nhánh sau khi bật thông tin KH
    [Arguments]     ${ma_dh}
    ${res}     Lấy thông tin đơn đặt hàng           ${ma_dh}
    Should have value in json                  ${res.json()}    $.Customer
    ${res}     Lấy thông tin khách hàng theo sđt    ${res.json()['Customer']['ContactNumber']}
    ${cus_name}         get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id_branch}")].Name
    ${cus_contact}      get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id_branch}")].ContactNumber
    ${cus_address}      get value from json    ${res.json()}    $..Data[?(@.Code=="KHTTS${buyer_id_branch}")].Address
    should be equal as strings      ${cus_name[0]}         ${ten_kh}
    should be equal as strings      ${cus_contact[0]}      ${dien_thoai}
    should be equal as strings      ${cus_address[0]}      ${dia_chi}

Kiểm tra không tạo mới khách hàng
    [Arguments]     ${ma_dh}
    ${res}     Lấy thông tin đơn đặt hàng           ${ma_dh}
    ${res}     Lấy thông tin khách hàng theo sđt    ${res.json()['DeliveryDetail']['ContactNumber']}
    should be equal as numbers                      ${res.json()['Total']}      0