*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
&{trang_thai_hd_dic}                        1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công  7=Đang lấy hàng    9=Đã lấy hàng
&{trang_thai_dh_dic}                        Phiếu tạm=1  Đang giao hàng=2  Hoàn thành=3  Đã hủy=4
@{list_SKU_sp_tren_san_1}                   12111841
@{list_ten_sp_tren_san_1}                   Gấu Bông Gối Ôm Hình Hải Cẩu Dễ Thương Vải 3D Siêu Mịn 50cm Quà Tặng Độc Lạ
@{list_gia_sp_1}                            6000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto create oder Tiki Bút bi
@{list_ma_hang_KV_1}                        ATtikicreateODERcase1
@{thanh_tien_1}                             12000

*** Test Cases ***
[Tiki] Tạo đơn đặt hàng trên KV trạng thái processing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]     KOL-7750    order    tiki    api   system   smoke   dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng đơn hàng                                               tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     processing
    Kiểm tra trạng thái đơn hàng                                    ${ma_dh_kv}           Phiếu tạm

[Tiki] Tạo đơn đặt hàng trên KV trạng thái queueing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]    KOL-7751   order    tiki    system    api   dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng đơn hàng                                               tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     queueing
    Kiểm tra trạng thái đơn hàng                                    ${ma_dh_kv}           Phiếu tạm

[Tiki] Huỷ đơn đặt hàng trên KV
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]    KOL-7752   order     tiki   api    system     dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng đơn hàng                                               tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     canceled
    Kiểm tra trạng thái đơn hàng                                    ${ma_dh_kv}           Đã hủy

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready_to_ship - shipping
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]     KOL-7753    tiki    smoke    dev   api   order
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng đơn hàng                                               tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang giao hàng

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_tiki}      ${ma_sp_kv}
    run keyword and ignore error                   Delete product mapping Tiki thr API         ${tiki_shop}    ${ma_sp_kv}
    Mapping product with tiki thr API              ${tiki_shop}        ${ma_sku_tiki}          ${ma_sp_kv}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}

Tạo đơn đặt hàng trên sàn Tiki
    [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}     get from dictionary    ${info}     ma_dh_tiki
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${thanh_pho}            get from dictionary    ${info}     thanh_pho
    ${khu_vuc}              get from dictionary    ${info}     khu_vuc
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_item_id}          get from dictionary    ${info}     item_id
    set test variable    ${ma_dh_kv}     DHTIKI_${get_ma_dh_tiki}
    set test variable    ${ma_kh}        KHTIKI${get_ma_dh_tiki}
    set test variable    ${ma_hd_Kv}     HDTIKI_${get_ma_dh_tiki}
    set test variable    ${get_ma_dh_tiki}        ${get_ma_dh_tiki}
    set test variable    ${get_item_id}  ${get_item_id}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${thanh_pho}    ${thanh_pho}
    set test variable    ${khu_vuc}      ${khu_vuc}
    log to console      Check mã đơn hàng ${ma_dh_kv}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${ma_dh_kv}      ${trang_thai}
    ${get_trang_thai}   get from dictionary     ${trang_thai_dh_dic}      ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert values by status    ${ma_dh_kv}     ${get_trang_thai}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    ${get_trang_thai}   convert to string    ${get_trang_thai[0]}
    ${get_trang_thai}   get from dictionary      ${trang_thai_hd_dic}      ${get_trang_thai}
    should be equal as strings    ${get_trangthai}     ${trang_thai}

Chuyển trạng thái đơn hàng
    [Arguments]    ${get_ma_dh_tiki}    ${input_trangthai_tiki}
    wait until keyword succeeds    ${retry}     1s     Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${input_trangthai_tiki}