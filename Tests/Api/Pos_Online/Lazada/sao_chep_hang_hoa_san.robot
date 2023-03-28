*** Settings ***
Resource           sao_chep_hang_hoa_san_kw.robot

<<<<<<< HEAD
Suite Setup        Login qua API    DauTshop
*** Variables ***
=======
Suite Setup        Login qua API    ${lzd_shop_1}
*** Variables ***
${lzd_shop_1}            DauTshop
${lzd_shop_2}            ${lazada_shop}
>>>>>>> feature/KOL-6000
${parent_item_id_1}      2107056961
${Item_id_1}             9930838169
${Item_id_2}             6183889561
${ma_sp_kv}              2111442275-1670292850259-1
<<<<<<< HEAD
${ton_kho}               1000
${giá}                   66,000

*** Test Cases ***
[Lazada] Check sao chép tất cả trên 1 shop
    [Tags]    KOL-15468    #1111    #pos-api    system     dev       tiktok    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép tất cả hàng hóa trên 1 shop                   DauTshop
    Kiểm tra hàng hóa sau khi sao chép                     DauTshop
    [Teardown]     run keyword and ignore error    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop

[Lazada] Sao chép hàng thuộc tính
    [Tags]    KOL-15451
    Lấy thông tin hàng hóa cùng ParentItemId               ${parent_item_id_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép nhiều hàng hóa trên sàn theo parent item id   DauTshop     ${parent_item_id_1}
    [Teardown]     run keyword and ignore error     Xóa HH vừa sao chép theo Parent_Id        DauTshop           ${parent_item_id_1}

[Lazada] Sao chép sản phẩm từ nhiều shop lazada khác nhau
    [Tags]   KOL-15454
    Lấy thông tin hàng hóa theo ItemId                     71920                         9930838169
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                 DauTshop                      9930838169
    Lấy thông tin hàng hóa theo ItemId                     71784                         6183889561
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            QUẦN ÁO BABY 1612600626
    Sao chép hàng hóa trên sàn theo ItemId                 QUẦN ÁO BABY 1612600626       6183889561
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id        DauTshop        9930838169
                  run keyword and ignore error   Xóa HH vừa sao chép theo item_id        QUẦN ÁO BABY 1612600626      6183889561

[Lazada] Sao chép hàng trên sàn đang có lk với hàng kv
   [Tags]        KOL-15457
   Kiểm tra mapping hàng hóa trước khi sao chép            DauTshop                      2111442275-1670292850259-1
   Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      9930838169
   Kiểm tra sau khi sao chép hàng đã có lk                 DauTshop                      Bát giấy dùng 1 lần     2111442275-1670292850259-1
   [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id        DauTshop     9930838169

[Lazada] Sao chép hàng ở kv sau đó đổi mã hàng sau đó sao chép lại
    [Tags]    KOL-15462
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                 DauTshop                      9930838168
    Sửa mã hàng kv sau khi sao chép                        2111442275-1670292850259-0    B001
    Sao chép hàng hóa trên sàn theo ItemId                 DauTshop                      9930838168
    Kiểm tra sau khi sao chép hàng đã có lk                DauTshop                      Bát giấy dùng 1 lần      2111442275-1670292850259-0
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id        DauTshop       9930838168

[Lazada] Hủy liên kết hàng hóa sau khi sao chép và đã bật auto mapping khi trùng SKU -Mã hàng
    [Tags]    KOL-15470
    [Setup]     Thay đổi channel id                         DauTshop
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      9930838168
    Hủy lk hàng hóa khi đang bật auto mapping               DauTshop                      2111442275-1670292850259-0

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop không bật đồng bộ tồn giá
    [Tags]   KOL-15485
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      9930838169
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá         Đồng bộ thông tin số lượng hàng hóa sẵn bán: Lazada shop: Nguyentrangtmk49@gmail.com,
    ...                                                          Số lượng sẵn bán: = Tồn kho - Đặt hàng ${ma_sp_kv} thành công: SL sẵn bán: ${ton_kho}

    #Kiểm tra đồng bộ tồn kho trên Lazada thông qua API     2111442275-1670292850259-1       ${ton_kho}
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá       Đồng bộ thông tin giá bán hàng hóa: Lazada shop: Nguyentrangtmk49@gmail.com, Bảng giá bán:
    ...                                                                         Bảng giá khuyến mãi: Bảng giá chung - ${ma_sp_kv} thành công: Giá bán:${giá}
    [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo item_id        DauTshop       9930838169

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop bật đồng bộ tồn giá
    [Tags]    KOL-15486
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      9930838169
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ tồn                                         lazada               # distribute_multimapping=${False}
    Bật đồng bộ giá                                         lazada
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi bật đồng bộ tồn giá        Đồng bộ thông tin số lượng hàng hóa sẵn bán: LAZADA shop: Nguyentrangtmk49@gmail.com, Số lượng sẵn bán: = Tồn kho - Đặt hàng - ${ma_sp_kv} thành công
    ...                                                          SL sẵn bán: ${ton_kho}
#    Kiểm tra nội dung đồng bộ trên lịch sử thao tác        Đồng bộ thông tin giá bán hàng hóa: Lazada shop: Nguyentrangtmk49@gmail.com, Bảng giá bán:
#    #...                                                                         Bảng giá khuyến mãi: Bảng giá chung - ${ma_sp_kv} thành công: Giá bán:${giá}
    [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo item_id        DauTshop       9930838169

[Lazada] Check chọn sẵn bảng giá KM đồng bộ sau đó sao chép
   [Tags]   KOL-15490
   Xóa tất cả hàng hóa đã sao chép trên 1 shop              DauTshop
   Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
   Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
   Bật đồng bộ giá                                          lazada     0     ${id_bang_gia}
   Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656066
   Kiểm tra thông tin hàng hóa trong bảng giá               20                20145        D001-Blue-36
   [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo item_id        DauTshop     9904656066

[Lazada] Sao chép hàng có khuyến mại và hàng không có khuyến mại
    [Tags]    KOL-15491
   Xóa tất cả hàng hóa đã sao chép trên 1 shop              DauTshop
   Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
   Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
   Bật đồng bộ giá                                          lazada     0     ${id_bang_gia}
   Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656066
   Kiểm tra thông tin hàng hóa trong bảng giá               20                20145        D001-Blue-36
   Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656065
   Kiểm tra thông tin hàng hóa trong bảng giá               20                20145        D001-Blue-35
   [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo Parent_Id        DauTshop           ${parent_item_id_1}




=======

*** Test Cases ***
[Lazada] Check sao chép tất cả trên 1 shop
#    [Tags]    KOL-15468    pos-api    system     dev       lazada    copyproduct    live
    #auto không có shop cố định để chạy sao chép tất cả
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}
    Sao chép tất cả hàng hóa trên 1 shop                   ${lzd_shop_1}
    Kiểm tra hàng hóa sau khi sao chép                     ${lzd_shop_1}
    [Teardown]     run keyword and ignore error    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}

[Lazada] Sao chép hàng thuộc tính
    [Tags]    KOL-15451    pos-api    system     dev       lazada    copyproduct    live
    Lấy thông tin hàng hóa cùng ParentItemId                ${parent_item_id_1}
    Kiểm tra và xóa hàng hóa KV trước khi sao chép         ${lzd_shop_1}     ${sku_hh_1}     ${sku_hh_1}     ${sku_hh_2}    ${sku_hh_3}    ${sku_hh_4}    ${sku_hh_5}
    Sao chép nhiều hàng hóa trên sàn theo parent item id    ${lzd_shop_1}     ${parent_item_id_1}
    [Teardown]     run keyword and ignore error     Xóa HH vừa sao chép theo Parent_Id        ${lzd_shop_1}           ${parent_item_id_1}

[Lazada] Sao chép sản phẩm từ nhiều shop lazada khác nhau
    [Tags]   KOL-15454    pos-api    system     dev       lazada    copyproduct    live
    Lấy thông tin hàng hóa theo ItemId                     71920                         ${Item_id_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép hàng hóa trên sàn theo ItemId                 DauTshop                      ${Item_id_1}
    Lấy thông tin hàng hóa theo ItemId                     71784                         ${Item_id_2}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            QUẦN ÁO BABY 1612600626
    Sao chép hàng hóa trên sàn theo ItemId                 QUẦN ÁO BABY 1612600626       ${Item_id_2}
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item sku        DauTshop        ${Item_id_1}
                  run keyword and ignore error   Xóa HH vừa sao chép theo item sku        QUẦN ÁO BABY 1612600626      ${Item_id_2}

[Lazada] Sao chép hàng trên sàn đang có lk với hàng kv
   [Tags]        KOL-15457    pos-api    system     dev       lazada    copyproduct    live
   Kiểm tra mapping hàng hóa trước khi sao chép            DauTshop                      ${ma_sp_kv}
   Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      ${Item_id_1}
   Kiểm tra sau khi sao chép hàng đã có lk                 DauTshop                      Bát giấy dùng 1 lần     2111442275-1670292850259-1
   [Teardown]    run keyword and ignore error              Xóa HH vừa sao chép theo item sku        DauTshop     ${Item_id_1}

[Lazada] Sao chép hàng ở kv sau đó đổi mã hàng sau đó sao chép lại
    [Tags]    KOL-15462    pos-api    system     dev       lazada    copyproduct    live
    [Setup]    run keyword and ignore error                 Delete product thr API       B001
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}     2111442275-1670292850259-0
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_1}                      9930838168
    Kiểm tra hàng hóa đã sao chép                           ${lzd_shop_1}     9930838168     "KvProductSku":"2111442275-1670292850259-0"      "KvProductFullName":"Bát giấy dùng 1 lần - Chiếc"
    ...                                                     "ItemName":"Bát giấy dùng 1 lần"    "ItemSku":"2111442275-1670292850259-0"
    Sửa mã hàng kv sau khi sao chép                         2111442275-1670292850259-0    B001
    Kiểm tra hàng hóa đã sao chép                           ${lzd_shop_1}     9930838168     "KvProductSku":"B001"      "KvProductFullName":"Bát giấy dùng 1 lần - Chiếc"
    ...                                                     "ItemName":"Bát giấy dùng 1 lần"     "ItemSku":"2111442275-1670292850259-0"
    Kiếm tra hàng hóa đã tồn tại liên kết                   ${lzd_shop_1}                      9930838168
    ...                                                     "error":"Hệ thống chỉ hỗ trợ tự động tạo và liên kết hàng hóa đối với hàng chưa liên kết
    ...                                                     - không tìm thấy sản phẩm chưa liên kết với input truyền vào"
    [Teardown]    run keyword and ignore error              Xóa HH vừa sao chép theo item sku        DauTshop       9930838168

[Lazada] Hủy liên kết hàng hóa sau khi sao chép và đã bật auto mapping khi trùng SKU -Mã hàng
    [Tags]    KOL-15470    pos-api    system     dev       lazada    copyproduct    live
    [Setup]     Thay đổi channel id                         DauTshop
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 2111442275-1670292850259-0
    Sao chép hàng hóa trên sàn theo ItemId                  DauTshop                      9930838168
    Kiểm tra hàng hóa đã sao chép                           ${lzd_shop_1}     9930838168     "KvProductSku":"2111442275-1670292850259-0"      "KvProductFullName":"Bát giấy dùng 1 lần - Chiếc"
    ...                                                     "ItemName":"Bát giấy dùng 1 lần"    "ItemSku":"2111442275-1670292850259-0"
    Hủy lk hàng hóa khi đang bật auto mapping               DauTshop                      2111442275-1670292850259-0
    ...                                                     Hàng đang tự động liên kết khi trùng Mã hàng - SKU. Bạn không thể hủy liên kết.
    [Teardown]     run keyword and ignore error             Xóa HH vừa sao chép theo item sku        DauTshop       9930838168

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop không bật đồng bộ tồn giá
    [Tags]   KOL-15485    pos-api    system     dev       lazada    copyproduct    live
    Thay đổi channel id                                     ${lzd_shop_2}
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_2}                 1039720
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_2}                      6167743537
    Lấy thông tin cấu hình thiết lập                        lazada       ${channel_id}
    Tắt đồng bộ giá                                         lazada
    Lấy thông tin cấu hình thiết lập                        lazada       ${channel_id}
    Tắt đồng bộ Tồn                                         lazada
    Thay đổi tồn giá sản phẩm KV                            1039720
    Kiểm tra không đồng bộ tồn giá lên sàn                  ${lzd_shop_2}                 1039720     ${ton}    ${gia}
    [Teardown]    run keyword and ignore error    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_2}                 1039720

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop bật đồng bộ tồn giá
    [Tags]    KOL-15486    pos-api    system     dev       lazada    copyproduct    live
    Thay đổi channel id                                     ${lzd_shop_2}
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_2}                 1039720
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_2}                      6167743537
    Lấy thông tin cấu hình thiết lập                        lazada       ${channel_id}
    Bật đồng bộ giá                                         lazada
    Lấy thông tin cấu hình thiết lập                        lazada       ${channel_id}
    Bật đồng bộ Tồn                                         lazada
    Thay đổi tồn giá sản phẩm KV                            1039720
    Kiểm tra đồng bộ tồn giá lên sàn                        ${lzd_shop_2}                 1039720     ${ton}    ${gia}
    [Teardown]    run keyword and ignore error              Xóa HH vừa sao chép theo item sku        ${lzd_shop_2}       6167743537

[Lazada] Check chọn sẵn bảng giá KM đồng bộ sau đó sao chép
    [Tags]   KOL-15490     pos-api    system     dev       lazada    copyproduct    live
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Thay đổi channel id                                     ${lzd_shop_1}
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 D001-Blue-36
    Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
    Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
    Bật đồng bộ giá                                          lazada     0     ${id_bang_gia}
    Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656066
    Kiểm tra thông tin hàng hóa trong bảng giá               80                ${id_bang_gia}        D001-Blue-36
    [Teardown]       run keywords    run keyword and ignore error    Xóa HH vừa sao chép theo item sku        DauTshop     9904656066
        ...         AND     Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
        ...         AND     Bật đồng bộ giá                                          lazada     0

[Lazada] Sao chép hàng có khuyến mại và hàng không có khuyến mại
    [Tags]    KOL-15491     pos-api    system     dev       lazada    copyproduct    live
    Kiểm tra bảng giá đã được tạo                                           AutoPricebook
    Thay đổi channel id                                     ${lzd_shop_1}
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 D001-Blue-36
    Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 D001-Blue-35
    Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
    Lấy thông tin cấu hình thiết lập                         lazada            ${channel_id}
    Bật đồng bộ giá                                          lazada     0      ${id_bang_gia}
    Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656066
    Kiểm tra thông tin hàng hóa trong bảng giá               80                ${id_bang_gia}        D001-Blue-36
    Sao chép hàng hóa trên sàn theo ItemId                   DauTshop          9904656065
    Kiểm tra thông tin hàng hóa trong bảng giá               80                ${id_bang_gia}        D001-Blue-35
    [Teardown]      run keywords      run keyword and ignore error    Xóa HH vừa sao chép theo Parent_Id        DauTshop           ${parent_item_id_1}
        ...         AND     Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 D001-Blue-36
        ...         AND     Kiểm tra và xóa hàng hóa KV trước khi sao chép          ${lzd_shop_1}                 D001-Blue-35
>>>>>>> feature/KOL-6000
