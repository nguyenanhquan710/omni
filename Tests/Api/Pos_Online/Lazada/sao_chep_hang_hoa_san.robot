*** Settings ***
Resource           sao_chep_hang_hoa_san_kw.robot

Suite Setup        Login qua API    ${lzd_shop_1}
*** Variables ***
${lzd_shop_1}            DauTshop
${parent_item_id_1}      2107056961
${Item_id_1}             9930838169
${Item_id_2}             6183889561
${ma_sp_kv}              2111442275-1670292850259-1
${ton_kho}               1000
${gia}                   66,000

*** Test Cases ***
[Lazada] Check sao chép tất cả trên 1 shop
    [Tags]    KOL-15468    pos-api    system   smoke   dev   live       lazada    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}
    Sao chép tất cả hàng hóa trên 1 shop                   ${lzd_shop_1}
    Lấy thông tin cấu hình thiết lập                       lazada               ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa                     lazada               ${True}
    Kiểm tra hàng hóa sau khi sao chép                     ${lzd_shop_1}
    [Teardown]     run keyword and ignore error    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}

[Lazada] Sao chép hàng thuộc tính
    [Tags]    KOL-15451     pos-api    system     dev   live       lazada    copyproduct
    Lấy thông tin hàng hóa cùng ParentItemId               ${parent_item_id_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}
    Sao chép nhiều hàng hóa trên sàn theo parent item id   ${lzd_shop_1}        ${parent_item_id_1}
    [Teardown]     run keyword and ignore error     Xóa HH vừa sao chép theo Parent_Id        ${lzd_shop_1}           ${parent_item_id_1}

[Lazada] Sao chép sản phẩm từ nhiều shop lazada khác nhau
    [Tags]   KOL-15454     pos-api    system     dev   live       lazada    copyproduct
    Lấy thông tin hàng hóa theo ItemId                     71920                ${Item_id_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}
    Sao chép hàng hóa trên sàn theo ItemId                 ${lzd_shop_1}        ${Item_id_1}
    Lấy thông tin hàng hóa theo ItemId                     71784                ${Item_id_2}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lazada_shop}
    Sao chép hàng hóa trên sàn theo ItemId                 ${lazada_shop}       ${Item_id_2}
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id        ${lzd_shop_1}        ${Item_id_1}
                  run keyword and ignore error   Xóa HH vừa sao chép theo item_id        ${lazada_shop}      ${Item_id_2}

[Lazada] Sao chép hàng trên sàn đang có lk với hàng kv
    [Tags]    KOL-15457      pos-api    system     dev   live       lazada    copyproduct
    [Setup]   Kiểm tra hàng hóa KV đã được tạo            ${ma_sp_kv}         ${ma_sp_kv}
    Kiểm tra mapping hàng hóa trước khi sao chép            ${lzd_shop_1}       2111442275-1670292850259-1     ${ma_sp_kv}
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_1}       ${Item_id_1}
    Kiểm tra sau khi sao chép hàng đã có lk                 ${lzd_shop_1}       Bát giấy dùng 1 lần     ${ma_sp_kv}
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id        ${lzd_shop_1}           ${Item_id_1}

[Lazada] Sao chép hàng ở kv sau đó đổi mã hàng sau đó sao chép lại
    [Tags]     KOL-15462        pos-api    system     dev   live       lazada    copyproduct
    [Setup]    run keyword and ignore error    delete product thr api         B001
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            ${lzd_shop_1}
    Sao chép hàng hóa trên sàn theo ItemId                 ${lzd_shop_1}                    9930838168
    Sửa mã hàng kv sau khi sao chép                        2111442275-1670292850259-0       B001
    Kiểm tra lỗi khi sao chép hàng đã có liên kết          ${lzd_shop_1}                    9930838168
    [Teardown]    run keyword and ignore error   Xóa HH vừa sao chép theo item_id           ${lzd_shop_1}       9930838168

[Lazada] Hủy liên kết hàng hóa sau khi sao chép và đã bật auto mapping khi trùng SKU -Mã hàng
    [Tags]    KOL-15470     pos-api    system     dev   live       lazada    copyproduct
    [Setup]     Thay đổi channel id                         ${lzd_shop_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             ${lzd_shop_1}
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_1}                      9930838168
    Hủy lk hàng hóa khi đang bật auto mapping               ${lzd_shop_1}                      2111442275-1670292850259-0

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop không bật đồng bộ tồn giá
    [Tags]   KOL-15485      pos-api    system     dev   live       lazada    copyproduct   live
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             ${lzd_shop_1}
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_1}                      ${Item_id_1}
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá                    Đồng bộ thông tin số lượng hàng hóa sẵn bán: Lazada shop
    ...                                                                                        Số lượng sẵn bán: = Tồn kho - Đặt hàng ${ma_sp_kv} thành công
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi tắt đồng bộ tồn giá                    Đồng bộ thông tin giá bán hàng hóa: Lazada shop:
    ...                                                                                         Bảng giá khuyến mãi: Bảng giá chung - ${ma_sp_kv} thành công
    [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo item_id        ${lzd_shop_1}       ${Item_id_1}

[Lazada] Check sao chép ở bước 2 sau khi kết nối shop bật đồng bộ tồn giá
    [Tags]    KOL-15486     pos-api    system     dev   live      lazada    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             ${lzd_shop_1}
    Sao chép hàng hóa trên sàn theo ItemId                  ${lzd_shop_1}                      ${Item_id_1}
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ tồn                                         lazada               # distribute_multimapping=${False}
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật đồng bộ giá                                         lazada
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác khi bật đồng bộ tồn giá        Đồng bộ thông tin số lượng hàng hóa sẵn bán: LAZADA shop: Nguyentrangtmk49@gmail.com, Số lượng sẵn bán: = Tồn kho - Đặt hàng - ${ma_sp_kv} thành công
    ...                                                          SL sẵn bán: ${ton_kho}
    [Teardown]    run keyword and ignore error    Xóa HH vừa sao chép theo item_id        ${lzd_shop_1}       ${Item_id_1}

[Lazada] Check chọn sẵn bảng giá KM đồng bộ sau đó sao chép
    [Tags]   KOL-15490     pos-api    system     dev     live     lazada    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop              ${lzd_shop_1}
    Kiểm tra bảng giá đã được tạo                            AutoPricebook
    Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
    Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
    Bật đồng bộ giá                                          lazada     0     ${id_bang_gia}
    Sao chép hàng hóa trên sàn theo ItemId                   ${lzd_shop_1}          9904656066
    Kiểm tra thông tin hàng hóa trong bảng giá               20            ${id_bang_gia}        D001-Blue-36001
    [Teardown]    Run keywords      run keyword and ignore error    Xóa HH vừa sao chép theo item_id        ${lzd_shop_1}     9904656066
    ...           AND               Bật đồng bộ giá                 lazada         0

[Lazada] Sao chép hàng có khuyến mại và hàng không có khuyến mại
    [Tags]    KOL-15491   pos-api    system     dev     live     lazada    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop              ${lzd_shop_1}
    Lấy ID bảng giá theo tên bảng giá                        AutoPricebook
    Lấy thông tin cấu hình thiết lập                         lazada           ${channel_id}
    Bật đồng bộ giá                                          lazada     0     ${id_bang_gia}
    Sao chép hàng hóa trên sàn theo ItemId                   ${lzd_shop_1}          9904656066
    Kiểm tra thông tin hàng hóa trong bảng giá               20                ${id_bang_gia}        D001-Blue-36001
    Sao chép hàng hóa trên sàn theo ItemId                   ${lzd_shop_1}          9904656065
    Kiểm tra thông tin hàng hóa trong bảng giá               20                ${id_bang_gia}        D001-Blue-35
    [Teardown]    Run keywords      run keyword and ignore error    Xóa HH vừa sao chép theo Parent_Id        ${lzd_shop_1}           ${parent_item_id_1}
    ...           AND               Bật đồng bộ giá                 lazada         0