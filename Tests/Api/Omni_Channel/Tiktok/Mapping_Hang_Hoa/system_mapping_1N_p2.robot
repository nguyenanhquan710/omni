*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    maping_hh_kw.robot

Suite Setup        Login qua API

*** Variables ***
*** Test Cases ***
Kiểm tra hủy bỏ liên kết khi bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi bằng cách Sửa Mã hàng KV trùng với sku khác
    [Documentation]    1. Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU      2. Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi
    ...     3. Sửa mã hàng KV đang có liên kết sàn trùng với SKU khác
    ...     EXCEPT    1. Bỏ liên kết với sku 7890 trên sàn    2. Mã hàng kv 6666 tự động liên kết với 2 sku 6666 trên sàn
    ...     3. LSTT:    Lưu log hủy bỏ liên kết với sku 7890    Lưu log liên kết hàng hóa với 2 sku 6666
    [Tags]     KOL-11138     tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error     Update product thr API     pro     11138tiktok11138     11138TiktokATCH38     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11138tiktok11138          11138TiktokATCH38     11158titok maping hh 1 - N khi xóa lk DMHH
    #Liên kết hàng A kv -B sàn
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      SP0001     ${ma_hh_kv}
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${sku_hh_san}
    #Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiktok                  auto_delete_mapping_product=${True}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok     auto_mapping_product=${True}
    Update product thr API                                          pro     ${ma_hh_kv}     ${sku_hh_san}     none     none
    # ${sku_hh_san} =  ${ma_hh_kv} sau khi Update product thr API
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            SP0001   ${sku_hh_san}
    Check liên kết 1 - N giữa SP sàn và KV                          ${sku_hh_san}     ${ten_hh_san_0}     ${ten_hh_san_1}
    [Teardown]     run keywords     run keyword and ignore error     Update product thr API     pro     11138tiktok11138     11138TiktokATCH38     none     none
        ...         AND    Lấy thông tin cấu hình thiết lập                                tiktok
        ...         AND    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiktok                  auto_delete_mapping_product=${False}

Kiểm tra chức năng xóa liên kết tại Thiết lập cửa hàng khi bật Tự động liên kết
    [Tags]    KOL-11157    tiktok      system    live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     ZZZIN1          ZZZIN1     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok              auto_mapping_product=${True}
    Xóa mapping hàng hóa trên sàn tiktok qua danh sách liên kết khi bật trùng sku       ${tiktok_shop}     ${ma_hh_kv}   ${item_id_0}     auto_mapping_pr=Yes
    ...     Hàng đang tự động liên kết khi trùng Mã hàng - SKU. Bạn không thể hủy liên kết.