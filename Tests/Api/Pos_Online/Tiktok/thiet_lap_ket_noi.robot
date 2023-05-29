*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           thiet_lap_ket_noi_kw.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_san_pham_tren_kv}

*** Variables ***
${ma_SKU_san_pham_tren_san}         14289POSolsjqqqq45
${ma_sp_kv}                         14289posOLKV67373
${ten_sp_kv}                        14289 Liên kết hh cho Tiktok thiết lập pos ol
*** Test Cases ***
[Tiktok] Kiểm tra icon "Thiết lập tính năng"
    [Tags]    KOL-14288    pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập             tiktok
    Bật/Tắt đồng bộ đơn hàng                     tiktok    is_sync_order=${False}    auto_sync_batch_expire=${False}    apply_all_batch_expire=${False}
    Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos        tiktok     "IsSyncOrder":false      "IsAutoSyncBatchExpire":false     "IsApplyAllBatchExpire":false
    Lấy thông tin cấu hình thiết lập             tiktok
    Bật/Tắt đồng bộ đơn hàng                     tiktok    is_sync_order=${True}    auto_sync_batch_expire=${True}    apply_all_batch_expire=${False}
    Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos        tiktok     "IsSyncOrder":true      "IsAutoSyncBatchExpire":true     "IsApplyAllBatchExpire":false

[Tiktok] Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]    KOL-14289     pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                tiktok
    Bật đồng bộ tồn                                 tiktok
    Lấy thông tin cấu hình thiết lập                tiktok
    Bật đồng bộ giá                                 tiktok
    Kiểm tra hàng hóa KV đã được tạo                                    ${ma_SKU_san_pham_tren_san}     14289POSolsjqqqq45 mapping trùng SKU Tiktok
    Lấy thông tin hàng hóa sàn Tiktok                                   ${ma_SKU_san_pham_tren_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                     ${ma_SKU_san_pham_tren_san}
    Lấy thông tin cấu hình thiết lập                                    tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                                  tiktok          auto_mapping_product=${True}
    Kiểm tra hàng hóa đã tự động mapping qua API                                ${ma_SKU_san_pham_tren_san}    ${ma_SKU_san_pham_tren_san}
    Thay đổi giá sản phẩm KV                                            ${ma_SKU_san_pham_tren_san}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_ban}    ${ma_SKU_san_pham_tren_san}
    Thay đổi tồn của sản phẩm Pos Online                                ${ma_SKU_san_pham_tren_san}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                  ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}    ${ton_moi}
    Kiểm tra Lịch sử đồng bộ                                            ${ma_SKU_san_pham_tren_san} thành công: SL sẵn bán: ${ton_moi}
    [Teardown]     run keywords     Lấy thông tin cấu hình thiết lập              tiktok
    ...             AND             Tùy chỉnh đồng bộ mapping hàng hóa            tiktok          auto_mapping_product=${True}

[Tiktok] Kiểm tra liên kết hàng hóa tại từng kết nối 1-n
    [Documentation]    check liên kết 1-n trên danh mục hh đang lỗi ko hiển thị, đang chờ dev build trên staging
    [Tags]    KOL-14290     pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${True}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${True}
#    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa
    Thay đổi giá sản phẩm KV                                        ${ma_hh_kv}
    Thay đổi tồn của sản phẩm Pos Online                            ${ma_hh_kv}
    #check đồng bộ
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${sku_hh_san}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_moi}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}

[Tiktok] Kiểm tra xóa liên kết hàng hóa
    [Tags]    KOL-14291    pos-api    system     dev       tiktok
    Lấy thông tin hàng hóa sàn Tiktok                                   ${ma_SKU_san_pham_tren_san}
    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}
    Xóa mapping hàng hóa trên sàn tiktok                                ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                     ${ma_SKU_san_pham_tren_san}
    Kiểm tra Lịch sử đồng bộ                                            Hủy bỏ liên kết hàng hóa: Tiktok shop: ${tiktok_shop} - ${ma_sp_kv} liên kết với ${item_id} - ${ma_SKU_san_pham_tren_san}

[Tiktok] Kiểm tra bộ lọc "Liên kết hàng hóa" tại từng kết nối
    [Tags]    KOL-14292     pos-api    system     dev       tiktok
    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Lấy danh sách đã liên kết hàng hóa Tiktok
    Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa          ${ma_sp_kv}
    Lấy danh sách chưa liên kết hàng hóa Tiktok
    Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa  ${ma_sp_kv}

[Tiktok] kiểm tra liên kết hàng hóa tay tại màn hình " Liên kết hàng hóa "
    [Tags]    KOL-14295    pos-api    system     dev       tiktok
    Kiểm tra hàng hóa KV đã được tạo                                    ${ma_sp_kv}     ${ten_sp_kv}
    Lấy thông tin hàng hóa sàn Tiktok                                   ${ma_SKU_san_pham_tren_san}
    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}
    Thay đổi giá sản phẩm KV                                            ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_ban}    ${ma_SKU_san_pham_tren_san}
    Thay đổi tồn của sản phẩm Pos Online                                ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                  ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}    ${ton_moi}
    Kiểm tra Lịch sử đồng bộ                                            ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}

Xóa danh sách hàng hóa liên kết kv
    [Tags]    prepare
    Lấy thông tin cấu hình thiết lập                                    tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                                  tiktok              auto_mapping_product=${True}
    Xóa hàng hóa đã liên kết trên kv

Xóa hàng hóa trên tiktok
    [Tags]    prepare
    Xóa hàng hóa tiktok hàng loạt
    
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}