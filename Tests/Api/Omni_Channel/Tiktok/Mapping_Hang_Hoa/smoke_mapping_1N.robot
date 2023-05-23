*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    maping_hh_kw.robot

Suite Setup        Login qua API

*** Variables ***
${sku_hh_11135}                 SP0001
${ten_hh_san_11135}             Bộ đồ chơi ghép hình cho bé trai - phát triển tư duy - KOL Auto
${ten_nhom}                     auto_test

*** Test Cases ***
[Tiktok] Kiểm tra mapping 1-n khi bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU bằng cách thêm mới hàng hóa kv tại DMHH có mã trùng với 1 sku chưa có liên kết nào
    [Documentation]   Thêm mới hàng hóa A ở KV trùng SKU SP B0, B1, B2 trên sàn tiktok  => TỰ ĐỘNG LIÊN KẾT SP B0, B1, B2 TRÊN SÀN VỚI SP A TRÊN KV
    ...      EXCEPT     Kiểm tra đồng bộ tồn        Kiểm tra đồng bộ giá        Kiểm tra lstt
    [Tags]      KOL-11132    tiktok    smoke   system    live    dev       api     mapping
    [Setup]     run keyword and ignore error                        delete product thr api              11132tiktokMAP
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${True}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${True}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ giá                                                 tiktok
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11132tiktokMAP          11132tiktokMAP     11132titok maping hh 1 - N khi thêm hh
    Tạo tồn ngẫu nhiên hh KV
    Tạo giá bán ngẫu nhiên hh KV
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok          auto_mapping_product=${True}
    Tạo hàng hoá KV trên trang Danh mục qua API                     ${ma_hh_kv}     ${ten_hh_kv}        ${ten_nhom}         ${gia_ban}      5000      ${ton_kho}
    Check liên kết 1 - N giữa SP sàn và KV                          ${ma_hh_kv}     ${ten_hh_san_0}     ${ten_hh_san_1}     ${ten_hh_san_2}
    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa      ${ma_hh_kv}         "ProductName":"${ten_hh_san_1}"    "ProductName":"${ten_hh_san_2}"     "ProductName":"${ten_hh_san_0}"
    # Kiểm tra đồng bộ tồn 7. Kiểm tra đồng bộ giá8. Kiểm tra lstt
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${sku_hh_san}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}
#    Kiểm tra Lịch sử đồng bộ     ${ten_hh_kv}

[Tiktok] Kiểm tra case thêm nhiều liên kết
    [Documentation]  1. Tại DMHH: Chọn mã hàng A     2. Chọn tab Liên kết kênh bán     3. Mở popup "Liên kết hàng lên sàn"
    ...    4. Click icon "+"     5. Chọn 1 hàng B để thêm liên kết (ĐÃ LIÊN KẾT VỚI 3 HH KV rồi)     6. Kiểm tra liên kết tại DMHH    7. Kiểm tra liên kết tại Thiết lập cửa hàng
    ...    8. Kiểm tra đồng bộ tồn9. Kiểm tra LSTT
    ...    EXPECT: Thêm liên kết thành công    + lưu lại log thêm mới liên kết + lưu lại log đồng bộ tồn của 4 sản phẩm
    [Tags]     KOL-11160    tiktok    smoke   live    dev       api     mapping
    [Setup]    run keyword and ignore error     Xóa mapping hàng hóa trên sàn tiktok                        ${tiktok_shop}          11132tiktokMAP
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok          auto_mapping_product=${True}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok          distribute_multimapping=${True}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11132tiktokMAP          11132tiktokMAP     11132titok maping hh 1 - N khi thêm hh
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}        ${ten_hh_kv}
    Tạo tồn ngẫu nhiên hh KV
    Tạo giá bán ngẫu nhiên hh KV
    Update product thr API                                          pro     ${ma_hh_kv}     none     ${gia_ban}     ${ton_kho}
    Check liên kết 1 - N giữa SP sàn và KV                          ${ma_hh_kv}             ${ten_hh_san_0}     ${ten_hh_san_1}
    #Chọn tab Liên kết kênh bán
    Mapping hàng hóa trên sàn                                       ${tiktok_shop}       11132tiktokMAP    ${ma_hh_kv}
#    Thêm liên kết hàng hóa lên sàn Tiktok tại tab liên kết kênh bán                     11132tiktokMAP            ${ma_hh_kv}
    # Kiểm tra liên kết tại Thiết lập cửa hàng
    Check liên kết 1 - N giữa SP sàn và KV                          ${ma_hh_kv}         11132tiktokMAP     ${ten_hh_san_0}     ${ten_hh_san_1}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${sku_hh_san}
    Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}

[Tiktok] Kiểm tra mapping 1-n khi bật Tự động liên kết các mặt hàng, nếu Mã hàng Khác SKU bằng cách thêm mới hàng hóa kv tại Thiết lập cửa hàng
    [Documentation]     1. Bật Tự động liên kết các mặt hàng, nếu trùng Mã hàng - SKU 2. Trên sàn có 3 hàng SKU giống nhau là 654321 và chưa có liên kết nào
    ...    3. Tại Thiết lập cửa hàng >> Danh sách liên kết >> Chọn 1 hàng tên enzym - sku: ZINZIN4 (KHÁC sku 654321): Click dấu + thêm hàng
    ...    4. Nhập mã hàng; 6543215. Giá: 35.0006. Tồn: 307. Kiểm tra liên kết tại DMHH
    ...    EXCEPT   Tạo hàng thành công Hàng vừa tạo liên kết với hàng ZINZIN4 và tự động liên kết với 3 hàng sku 654321
    ...    Liên kết tại DMHH:+ Tại cột sàn tiktok: có 3 sản phẩm SKU 654321 và 1 sản phẩm SKU ZINZIN4 đang liên kết với mã hàng KV 654321+ Tại bên phải sản phẩm có icon xóa+ Tại bên phải sản phẩm cuối cùng trong ds có icon xóa và icon "+"
    ...    4 hàng b,c,d và sku ZINZIN4 trên sàn đc đồng bộ giá: 35.000
    ...     Liên kết kênh bán: lưu lại liên kết của 4 sản phẩm Đồng bộ Tiktok: lưu lại thông tin đồng bộ giá + tồn của 4 sản phẩm
    [Tags]    KOL-11135    tiktok    smoke   live    dev       api     mapping
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok                  auto_mapping_product=${True}
    lấy thông tin cấu hình thiết lập                                tiktok
    Bật đồng bộ tồn                                                 tiktok                  distribute_multimapping=${true}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                     11132tiktokMAP          11132tiktokMAP     11132titok maping hh 1 - N khi thêm hh
    Tạo tồn ngẫu nhiên hh KV
    Tạo giá bán ngẫu nhiên hh KV
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}         ${ten_hh_kv}
    Update product thr API                                          pro     ${ma_hh_kv}     none     ${gia_ban}     ${ton_kho}
    Check liên kết 1 - N giữa SP sàn và KV                          ${ma_hh_kv}         ${ten_hh_san_0}     ${ten_hh_san_1}     ${ten_hh_san_2}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                ${sku_hh_11135}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}      ${sku_hh_11135}          ${ma_hh_kv}
    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa          ${ma_hh_kv}         "ProductName":"${ten_hh_san_1}    "ProductName":"${ten_hh_san_2}
    ...                                                             "ProductName":"${ten_hh_san_0}     "ProductName":"${ten_hh_san_11135}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${sku_hh_11135}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                  ${tiktok_shop}      ${gia_ban}       ${ma_hh_kv}
    Tính số lượng tồn khi liên kết 1 hh KV và 4 hh sàn              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_san}    ${sl_ton}
    Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU          ${tiktok_shop}    ${sku_hh_11135}    ${sl_ton}
    [Teardown]    run keyword and ignore error    Xóa mapping hàng hóa trên sàn tiktok      ${tiktok_shop}      ${sku_hh_11135}