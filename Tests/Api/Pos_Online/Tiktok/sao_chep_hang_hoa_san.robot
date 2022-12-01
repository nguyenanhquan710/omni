*** Settings ***
Resource           sao_chep_hang_hoa_san_kw.robot
Resource    ../../../../Web/KiotViet/dang_nhap.robot
Suite Setup        Login qua API
*** Variables ***
${sku_hh_trung_sku}         SP9934429747
${parent_item_id_1}         1729545627992426733
${sku_hh_san}               100000
${sku_hh_san_2}             15663tiktokCOPYhh
${ten_hh_kv_1}              bánh quy bơ sữa_bánh quy bơ sữa
${link_lien_ket_kenh_ban}   ${web_url}/posonline/#/setting/connection/list
*** Test Cases ***
[Tiktok] Check sao chép nhiều hàng hóa Trùng SKU trên 1 shop
    [Tags]     KOL-15653     pos-api    system     dev       tiktok    copyproduct
    [Setup]     run keyword and ignore error    delete product thr api          ${sku_hh_trung_sku}
    Lấy thông tin hàng hóa trùng sku sàn Tiktok               ${sku_hh_trung_sku}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn           ${item_id_0}      ${item_id_1}
    Sao chép hàng hóa trên sàn với hàng hóa trùng SKU         ${tiktok_shop}         ${sku_hh_trung_sku}
    Kiểm tra hàng hóa đã sao chép                             ${sku_hh_trung_sku}     "KvProductSku":"${sku_hh_trung_sku}"     "KvProductFullName":"${ten_hh_san_0}"
    Kiểm tra hàng hóa đã sao tại danh mục hàng hóa            ${ten_hh_kv_1}      "FullName":"${ten_hh_san_0}"     "Code":"${sku_hh_0}"
    [Teardown]     run keyword and ignore error    delete product thr api          ${sku_hh_trung_sku}

[Tiktok] Check bật đồng bộ SLB . bật phân bổ SLB sau khi sao chép
    [Tags]     KOL-15664     pos-api    system     dev       tiktok    copyproduct
    [Setup]     run keyword and ignore error    delete product thr api          ${sku_hh_san}
    #case 1 bật phân bổ số lượng tồn
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật đồng bộ tồn                                         tiktok     distribute_multimapping=${True}
    Lấy thông tin hàng hóa sàn Tiktok                       ${sku_hh_san}     ten_hh_san_1    item_id_hh_1     ParentItemId_1
    Lấy thông tin hàng hóa sàn Tiktok                       ${sku_hh_san_2}     ten_hh_san_2    item_id_hh_2     ParentItemId_2
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_san_2}
    Sao chép 1 hàng hóa trên sàn                            ${tiktok_shop}         ${sku_hh_san}
    Kiểm tra hàng hóa đã sao chép                           ${sku_hh_san}     "KvProductSku":"${sku_hh_san}"     "KvProductFullName":"${ten_hh_san_1}"
    # đổi tồn kho và giá
    Thay đổi tồn - giá của sản phẩm                        ${sku_hh_san}
    #maping hh này với sp khác
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}         ${sku_hh_san_2}     ${sku_hh_san}
    #Kiểm tra đồng bộ giá
    Kiểm tra đồng bộ giá trên tiktok thông qua API          ${tiktok_shop}    ${gia_moi}     ${sku_hh_san}
    Kiểm tra đồng bộ giá trên tiktok thông qua API          ${tiktok_shop}    ${gia_moi}     ${sku_hh_san_2}
    # kiểm tra đồng bộ tồn
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn       ${ton_kho_moi}
    Kiểm tra đồng bộ Tồn trên Tiktok bằng parent item id        ${tiktok_shop}     ${sl_ton}     ${ParentItemId_1}    ${ParentItemId_2}
    # CASE 2    Bật đồng bộ tồn
    [Teardown]     delete product thr api                   ${sku_hh_san}

[Tiktok] Check bật đồng bộ SLB . Không bật phân bổ SLB sau khi sao chép
    [Tags]     KOL-15663     pos-api    system     dev       tiktok    copyproduct
    [Setup]     run keyword and ignore error    delete product thr api          ${sku_hh_san}
    #case 2 Tắt phân bổ số lường tồn
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật đồng bộ tồn                                         tiktok     distribute_multimapping=${False}
    Lấy thông tin hàng hóa sàn Tiktok                       ${sku_hh_san}       ten_hh_san_1    item_id_hh_1     ParentItemId_1
    Lấy thông tin hàng hóa sàn Tiktok                       ${sku_hh_san_2}     ten_hh_san_2    item_id_hh_2     ParentItemId_2
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_san_2}
    Sao chép 1 hàng hóa trên sàn                            ${tiktok_shop}         ${sku_hh_san}
    Kiểm tra hàng hóa đã sao chép                           ${sku_hh_san}     "KvProductSku":"${sku_hh_san}"     "KvProductFullName":"${ten_hh_san_1}"
    # đổi tồn kho và giá
    Thay đổi tồn - giá của sản phẩm                        ${sku_hh_san}
    #maping hh này với sp khác
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok        ${tiktok_shop}         ${sku_hh_san_2}     ${sku_hh_san}
    #Kiểm tra đồng bộ giá
    Kiểm tra đồng bộ giá trên tiktok thông qua API          ${tiktok_shop}    ${gia_moi}     ${sku_hh_san}
    Kiểm tra đồng bộ giá trên tiktok thông qua API          ${tiktok_shop}    ${gia_moi}     ${sku_hh_san_2}
    # kiểm tra đồng bộ tồn
    Kiểm tra đồng bộ Tồn trên Tiktok bằng parent item id        ${tiktok_shop}     ${list_ton_kho}     ${ParentItemId_1}    ${ParentItemId_2}
    [Teardown]     delete product thr api                   ${sku_hh_san}

[Tiktok] Check sao chép các hàng phân loại từ hàng hóa đã chọn trên 1 shop
    [Tags]     KOL-15651     pos-api    system     dev       tiktok    copyproduct
    Lấy thông tin hàng hóa cùng ParentItemId                ${parent_item_id_1}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_0}         ${sku_hh_1}         ${sku_hh_2}
    Xóa hàng hóa sao chép tại KV                            ${sku_hh_0}         ${sku_hh_1}         ${sku_hh_2}
    Sao chép nhiều hàng hóa trên sàn theo parent item id    ${tiktok_shop}      ${parent_item_id_1}
    Kiểm tra hàng hóa đã sao chép                           ${item_id_0}        "KvProductSku":"${sku_hh_0}"     "KvProductFullName":"${ten_hh_san_0}"
    Kiểm tra hàng hóa đã sao chép                           ${item_id_1}        "KvProductSku":"${sku_hh_1}"     "KvProductFullName":"${ten_hh_san_1}"
    Kiểm tra hàng hóa đã sao chép                           ${item_id_2}        "KvProductSku":"${sku_hh_2}"     "KvProductFullName":"${ten_hh_san_2}"
    Kiểm tra hàng hóa đã sao tại danh mục hàng hóa          ${ten_hh_kv_1}      "FullName":"${ten_hh_san_0}"     "Code":"${sku_hh_0}"
    ...    "FullName":"${ten_hh_san_1}"    "Code":"${sku_hh_1}"         "FullName":"${ten_hh_san_2}"    "Code":"${sku_hh_2}"

[Tiktok] Check sao chép tất cả trên 1 shop
    [Tags]     15654    pos-api    system     dev       tiktok    copyproduct
    Xóa tất cả hàng hóa đã sao chép trên 1 shop                     Dancer
    Sao chép tất cả hàng hóa trên 1 shop                            Dancer
    Kiểm tra hàng hóa đã sao chép đúng                              Dancer
    [Teardown]     Xóa tất cả hàng hóa đã sao chép trên 1 shop      Dancer

[Tiktok] Check case sao chép tất cả /1 shop sau đó bật thiết lập auto mapping khi trùng SKU
    [Tags]    1111    #KOL-15659
    Đăng nhập quản lý trên Kiotviet                         ${web_url}       ${account}      ${password}
    Go to                                                   ${link_lien_ket_kenh_ban}
    Tắt quảng cáo FB
    Xóa tất cả hàng hóa đã sao chép trên 1 shop             Dancer
    Sao chép tất cả hàng hóa trên 1 shop                    Dancer
    Kiểm tra hàng hóa trước khi bật thiết lập tự động mapping       J001
    Đi đến màn hình thiết lập channel
    Thiết lập cửa hàng
    Kiểm tra hàng hóa sau khi bật thiết lập tự động mapping             J001
    [Teardown]     run keywords    close all browsers      AND    Xóa tất cả hàng hóa đã sao chép trên 1 shop             Dancer











