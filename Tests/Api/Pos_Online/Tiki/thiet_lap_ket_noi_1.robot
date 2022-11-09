*** Settings ***
Resource           ../../../../Api/import.robot
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           tao_don_dat_hang_kw.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             Ngăn kéo đựng tiền KPOS CK-410 (Nhập khẩu)
@{SKU_sp_tren_san_tiki}             CK-410
@{ten_sp_kv}                        sp tiki pos
@{ma_sp_kv}                         SP9555561150

#@{so_luong_sp_tiki}                 1
#@{gia_san_pham}                     50000
#@{list_ten_sp_tren_san_tiki}        Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
#@{List_SKU_sp_tren_san_tiki}        TIKI001     AUTOinventoryCaseTiki      TIKI003
#@{list_so_luong_sp_tiki}            1           2            3
#@{list_gia_san_pham}                50000       30000        20000

#Phương thức vận chuyển
${SUITE_DOCUMENTATION}              seller_delivery = Nhà bán vận hành
...                                 dropship = Giao từ nhà bán
...                                 tiki_delivery = Tiki giao hàng
...                                 cross_border = Giao từ nước ngoài
...                                 instant_delivery = Dịch vụ

*** Test Cases ***
Kiểm tra bộ lọc " Liên kết hàng hóa " tại từng kết nối
    [Tags]    KOL-14662
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki
    Lấy danh sách đã liên kết hàng hóa Tiktok
    Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa          ${ma_sp_kv}
    Lấy danh sách chưa liên kết hàng hóa Tiktok
    Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa  ${ma_sp_kv}