*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    maping_hh_kw.robot

Suite Setup        Login qua API

*** Variables ***
${sku_hh_11135}                 SP0001
${ten_hh_san_11135}             bộ đồ chơi ghép hình - loại 1
${ten_nhom}                     auto_test

*** Test Cases ***
Kiểm tra chức năng xóa liên kết tại DMHH khi tắt Tự động liên kết
    [Documentation]    1. Tắt Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU2. Mã hàng 98765 đang liên kết trùng sku với 3 hàng tiktok123, tiktok124, tiktok1253.
    ...    Tại DMHH: Chọn hàng 98765 >> Tab Liên kết kênh bán >> Mở popup "Liên kết hàng lên sàn"4. Cột sàn Tiktok: Click xóa 1 liên kết của hàng tiktok123
    ...    EXCEPT     Xóa thành công    Mã hàng 98765 chỉ còn 2 liên kết với tiktok124 và tiktok125 Kiểm tra liên kết tại Thiết lập cửa hàng chỉ còn 2 liên kết ủa hàng tiktok124 và tiktok125
    ...    Chia lại tồn:+ hàng tiktok124 có tồn: 10+ hàng tiktok125 có tồn: 9
    ...    LSTT:+ lưu lại log hủy bỏ liên kết giữa hàng tiktok123 và mã hàng 98765+ lưu lại log đồng bộ tông của 2 hàng tiktok124 và tiktok125
    [Tags]     11158    tiktok      system    live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    Lấy tồn kho HH KV                                               ${ma_hh_kv}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok              auto_mapping_product=${False}
    Xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa      ${sku_hh_san}       ${item_id_0}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}       ${item_id_0}
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok bằng item id                   ${tiktok_shop}      ${sl_ton}    ${parent_item_id_1}    ${parent_item_id_2}

Kiểm tra chức năng xóa liên kết tại DMHH khi Bật Tự động liên kết
    [Tags]     11156    tiktok      system    live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${True}
    Xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa khi bật trùng sku      ${ma_hh_kv}   ${item_id_0}
    ...     Hàng đang tự động liên kết khi trùng Mã hàng - SKU. Bạn không thể hủy liên kết.

Check xóa hàng KV khi liên kết hh 1-N
    [Tags]     11140     tiktok      system    live    dev       api     mapping
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    delete product thr api                                          ${ma_hh_kv}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_0}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_1}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_2}

Kiểm tra mapping 1-n khi Tắt "Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU" bằng cách thêm mới hàng hóa kv tại Thiết lập cửa hàng
    [Documentation]     1. Tắt Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU    2. Trên sàn có 3 hàng SKU giống nhau là 11111 và chưa có liên kết nào
    ...     3. Tại Thiết lập cửa hàng >> Danh sách liên kết >> Chọn 1 hàng sku 11111: Click dấu + thêm hàng4. Nhập mã hàng: 111115. Giá: 35.0006. Tồn: 307. Kiểm tra ds liên kết tại Thiết lập cửa hàng8. Kiểm tra liên kết tại DMHH
    ...     EXCEPT    Liên kết tại Thiết lập cửa hàng: + Mã hàng 11111 KV chỉ liên kết với 1 sku 11111 vừa chọn+ Không tự động map với 2 sku 11111 còn lại
    ...     Liên kết tại DMHH:+ Chỉ có 1 liên kết với 1 sku 11111+ Tại bên phải sản phẩm sàn hiển thị icon xóa và "+"
    [Tags]     KOL-11142    tiktok      system    live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${False}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    Kiểm tra không có liên kết giữa hh KV và sàn                    ${ma_hh_kv}    ${item_id_1}
    Kiểm tra không có liên kết giữa hh KV và sàn                    ${ma_hh_kv}    ${item_id_2}

Kiểm tra mapping 1-n khi Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU bằng cách update mã hàng ở KV trùng sku trên sàn
    [Documentation]    1. Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU    2. Trên sàn có 3 hàng SKU giống nhau là 7890 và chưa có liên kết nào
    ...    3. Tại DMHH: Sửa 1 mã hàng chưa có liên kết nào thành 7890    4. Kiểm tra liên kết tại DMHH    5. Kiểm tra liên kết tại Thiết lập cửa hàng
    ...    6. Kiểm tra đồng bộ tồn    7. Kiểm tra đồng bộ giá     8. Kiểm tra lstt
    [Tags]     KOL-11136    tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error      Update product thr API     pro     11136tiktok11136     11136tiktokkhacSKU     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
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

Kiểm tra hủy bỏ liên kết 1-n khi bật "Xóa liên kết hàng hóa nếu mã hàng thay đổi" bằng cách Update mã hàng hóa ở KV
    [Documentation]    1. Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi 2. Tại DMHH KV: Sửa mã hàng 123456 thành 123456aa
    ...     3. Kiểm tra liên kết tại DMHH    4. Kiểm tra liên kết tại Thiết lập cửa hàng    5. Kiểm tra lstt
    ...     EXCEPT    Tại mục Kênh bán Tiktok Shop không còn hàng liên kết, hiển thị  "Chưa liên kết hàng"
    ...     Khi click "Chưa liên kết hàng": mở popup "Liên kết hàng lên sàn", tại cột shop tiktok không còn hàng nào liên kết
    ...     3 sku 123456 trên sàn không còn liên kết với hàng kv     LSTT: Liên kết kênh bán: Lưu lại thông tin hủy bỏ liên kết của các hàng hóa
    [Tags]     KOL-11137    tiktok      system    live    dev       api     mapping
    [Setup]     run keyword and ignore error     Update product thr API     pro     tiktokmap1N8789_11137     tiktokmap1N8789     none     none
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=True
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     tiktokmap1N8789          tiktokmap1N8789     11158titok maping hh 1 - N khi xóa lk DMHH
    Lấy Item ID của sản phẩm                                        ${sku_hh_san}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_0}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_san}     ${ma_hh_kv}    ${item_id_2}
    #Bật Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi        tiktok                  auto_delete_mapping_product=${True}
    Update product thr API                                          pro     ${ma_hh_kv}     tiktokmap1N8789_11137     none     none
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_0}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_1}
    Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn            ${sku_hh_san}   ${item_id_2}
    [Teardown]     run keyword and ignore error     Update product thr API     pro     tiktokmap1N8789_11137     tiktokmap1N8789     none     none