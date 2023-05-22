*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    maping_hh_kw.robot

Suite Setup        Login qua API

*** Variables ***
*** Test Cases ***
[Tiktok] Kiểm tra mapping 1-n khi Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU bằng cách update mã hàng ở KV trùng sku trên sàn
    [Documentation]    1. Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU    2. Trên sàn có 3 hàng SKU giống nhau là 7890 và chưa có liên kết nào
    ...    3. Tại DMHH: Sửa 1 mã hàng chưa có liên kết nào thành 7890    4. Kiểm tra liên kết tại DMHH    5. Kiểm tra liên kết tại Thiết lập cửa hàng
    ...    6. Kiểm tra đồng bộ tồn    7. Kiểm tra đồng bộ giá     8. Kiểm tra lstt
    [Tags]     KOL-11136    tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error      Update product thr API     pro     11136tiktok11136     11136tiktokkhacSKU     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${True}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11136tiktok11136          11136tiktokkhacSKU     11136titok maping hh 1 - N khi khac sku 1114e54
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${True}
    Tạo tồn ngẫu nhiên hh KV
    Tạo giá bán ngẫu nhiên hh KV
    Update product thr API                                          pro     ${ma_hh_kv}     ${sku_hh_san}     ${gia_ban}     ${ton_kho}
    Check liên kết 1 - N giữa SP sàn và KV                          ${sku_hh_san}         ${sku_hh_san}     ${ten_hh_san_0}     ${ten_hh_san_1}    ${ten_hh_san_2}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${sku_hh_san}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}

[Tiktok] Kiểm tra chức năng xóa liên kết tại Thiết lập cửa hàng khi bật Tự động liên kết
    [Tags]    KOL-11157    tiktok      system    live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${True}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok              auto_mapping_product=${True}
    Xóa mapping hàng hóa trên sàn tiktok qua danh sách liên kết khi bật trùng sku         ${ma_hh_kv}   ${item_id_0}
    ...     Hàng đang tự động liên kết khi trùng Mã hàng - SKU. Bạn không thể hủy liên kết.

[Tiktok] Kiểm tra mapping 1-n khi Tắt/Bật "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách thêm mới hàng hóa kv tại DMHH
    [Documentation]     1. Tắt Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU    2. Trên sàn có 3 hàng SKU giống nhau là abc123 và chưa có liên kết nào
    ...     3. Tại DMHH KV: Tạo hàng có mã: abc123    =>    Mã hàng abc123 KV KHÔNG tự động liên kết với 3 sản phẩm có SKU abc123 trên sàn
    [Tags]     KOL-11141    tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error                        Delete product thr API      tiktokmap1N8789
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok     auto_mapping_product=${False}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    #Sleep để check sau 1 khoảng thời gian không tự động liên kết HH lên sàn
    Chờ không đồng bộ thay đổi lên sàn
    Kiểm tra không có liên kết giữa hh KV và sàn                    ${ma_hh_kv}    ${item_id_0}
    Kiểm tra không có liên kết giữa hh KV và sàn                    ${ma_hh_kv}    ${item_id_1}
    Kiểm tra không có liên kết giữa hh KV và sàn                    ${ma_hh_kv}    ${item_id_2}

[Tiktok] Kiểm tra hủy bỏ liên kết khi Tắt "Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi" bằng cách Sửa Mã hàng KV
    [Documentation]    1. Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi    2. Tại DMHH KV: Sửa mã hàng 654321 thành 654321aa    3. Kiểm tra liên kết tại DMHH
    ...    4. Kiểm tra liên kết tại Thiết lập cửa hàng    => EXPECT:    Vẫn giữ liên kết với 4 hàng b,c,d và enzym ở DMHH và Thiết lập cửa hàng
    [Tags]    KOL-11139    tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error     Update product thr API        pro     11138Tiktok8888     11138TiktokATCH38     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiktok                  auto_delete_mapping_product=${False}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11138tiktok11138          11138TiktokATCH38     11158titok maping hh 1 - N khi xóa lk DMHH
    #Liên kết hàng A kv -B sàn
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}       ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}       ${item_id_1}
    #Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi
    Update product thr API                                          pro     ${ma_hh_kv}     11138Tiktok8888     none     none
    # ${sku_hh_san} =  ${ma_hh_kv} sau khi Update product thr API
    Check liên kết 1 - N giữa SP sàn và KV                          11138Tiktok8888     ${ten_hh_san_0}     ${ten_hh_san_1}
    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa      11138Tiktok8888        "ProductName":"${ten_hh_san_0}"    "ProductName":"${ten_hh_san_1}"
    [Teardown]     run keyword and ignore error     Update product thr API        pro     11138Tiktok8888     11138TiktokATCH38     none     none

[Tiktok] Kiểm tra hủy bỏ liên kết khi bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi bằng cách Sửa Mã hàng KV trùng với sku khác
    [Documentation]    1. Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU      2. Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi
    ...     3. Sửa mã hàng KV đang có liên kết sàn trùng với SKU khác
    ...     EXCEPT    1. Bỏ liên kết với sku 7890 trên sàn    2. Mã hàng kv 6666 tự động liên kết với 2 sku 6666 trên sàn
    ...     3. LSTT:    Lưu log hủy bỏ liên kết với sku 7890    Lưu log liên kết hàng hóa với 2 sku 6666
    [Tags]     KOL-11138     tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error     Update product thr API     pro     11138tiktok11138     11138TiktokATCH38     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${True}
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
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            SP0001
    Check liên kết 1 - N giữa SP sàn và KV                          ${sku_hh_san}     ${ten_hh_san_0}     ${ten_hh_san_1}
    [Teardown]     run keywords     run keyword and ignore error     Update product thr API     pro     11138tiktok11138     11138TiktokATCH38     none     none
        ...         AND    Lấy thông tin cấu hình thiết lập                                tiktok
        ...         AND    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiktok                  auto_delete_mapping_product=${False}