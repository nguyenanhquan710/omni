*** Settings ***
Resource                xu_ly_don_lazada_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Variables ***
#@{list_sku_san}
*** Test Cases ***
[Lazada] Tab xử lý đơn - Đã xử lý - Đơn Lazada - đã cài đặt - chi tiết đơn - in phiếu giao
    [Tags]     KOL-15126    dev     api-mobile    lazada
#    Kiểm tra hàng hóa KV đã được tạo      47d5dhlazada    Tạo đơn mobile lazada 47d5dhlazada
#    Kiểm tra hàng hóa đã mapping đúng sản phẩm      47d5dhlazada     11026164
#    Tạo đơn đặt hàng trên sàn Lazada    47d5dhlazada    pending
    Tìm kiếm đơn hàng lazada theo tab     33767786
