*** Settings ***
Resource           sao_chep_hang_hoa_san_kw.robot
Resource    ../../../../Web/KiotViet/dang_nhap.robot
Suite Setup        Login qua API
*** Variables ***
${parent_item_id_1}      2107056961
${Item_id_1}             9930838169
${Item_id_2}             6183889561

*** Test Cases ***
[Lazada] Check sao chép tất cả trên 1 shop
    [Tags]     1111    #pos-api    system     dev       tiktok    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop          DauTshop
    Sao chép tất cả hàng hóa trên 1 shop                 DauTshop
    Kiểm tra hàng hóa sau khi sao chép                   DauTshop

[Lazada] Sao chép hàng thuộc tính
     [Tags]    KOL-15451
    Lấy thông tin hàng hóa cùng ParentItemId               ${parent_item_id_1}
    Xóa tất cả hàng hóa đã sao chép trên 1 shop            DauTshop
    Sao chép nhiều hàng hóa trên sàn theo parent item id   DauTshop     ${parent_item_id_1}

[Lazada] Sao chép sản phẩm từ nhiều shop lazada khác nhau
     [Tags]   KOL-15454
    Lấy thông tin hàng hóa theo ItemId             71920                       9930838169
    Xóa tất cả hàng hóa đã sao chép trên 1 shop    DauTshop
    Sao chép hàng hóa trên sàn theo ItemId         DauTshop                    9930838169
    Lấy thông tin hàng hóa theo ItemId             71784                       6183889561
    Xóa tất cả hàng hóa đã sao chép trên 1 shop    QUẦN ÁO BABY 1612600626
    Sao chép hàng hóa trên sàn theo ItemId         QUẦN ÁO BABY 1612600626     6183889561

[Lazada] Sao chép hàng trên sàn đang có lk với hàng kv
    [Tags]    KOL-15468
   Kiểm tra mapping hàng hóa trước khi sao chép    DauTshop                    2111442275-1670292850259-1
   Sao chép hàng hóa trên sàn theo ItemId          DauTshop                    9930838169
   Kiểm tra sau khi sao chép hàng đã có lk         DauTshop                    Bát giấy dùng 1 lần

[Lazada] Sao chép hàng ở kv sau đó đổi mã hàng sau đó sao chép lại
     [Tags]     1111
    Xóa tất cả hàng hóa đã sao chép trên 1 shop          DauTshop
    Sao chép hàng hóa trên sàn theo ItemId               DauTshop                    9930838168
    Sửa mã hàng kv sau khi sao chép                      B0001











