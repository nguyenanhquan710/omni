*** Settings ***
Resource                tu_dong_tao_hang_hoa_kw.robot

Test Setup              Login qua API
*** Variables ***
*** Test Cases ***
[Shopee] Check Off thiết lập tự động sao chép khi có hàng hóa mới
    [Tags]     KOL-1624  shopee   smoke   system   live    dev  api
#    Lấy Thông Tin Cấu Hình Thiết Lập                                            shopee
#    Bật/Tắt tự động sao chép hàng hóa khi có hàng hóa mới tạo trên sàn          shopee          is_auto_copy_product=false
    Đăng bán sản phẩm lên sàn với hàng không có phân loại
#    [Teardown]     Xóa hàng hóa trên shopee       ${item_id}
