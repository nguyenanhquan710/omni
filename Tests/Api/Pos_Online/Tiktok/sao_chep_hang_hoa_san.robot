*** Settings ***
Resource           sao_chep_hang_hoa_san_kw.robot

Suite Setup        Login qua API
*** Variables ***
${parent_item_id_1}             1729545627992426733
${sku_hh_san}               100000
${ten_hh_kv_1}              bánh quy bơ sữa_bánh quy bơ sữa
*** Test Cases ***
Lấy dhjdkkd
    Kiểm tra hàng hóa đã sao chép       1729545627992623341

[Tiktok] Check sao chép hàng hóa thường từ hàng hóa đã chọn trên 1 shop
    [Tags]     KOL-15651     pos-api    system     dev       tiktok    copyproduct
    [Setup]     run keyword and ignore error    delete product thr api          ${sku_hh_san}
    Lấy thông tin hàng hóa sàn Tiktok                    ${sku_hh_san}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn      ${sku_hh_san}
    Sao chép 1 hàng hóa trên sàn                         ${tiktok_shop}         ${sku_hh_san}
    Kiểm tra hàng hóa đã sao chép                        ${sku_hh_san}     "KvProductSku":"${sku_hh_san}"     "KvProductFullName":"${ten_hh_san}"
    [Teardown]     delete product thr api          ${sku_hh_san}

[Tiktok] Check sao chép các hàng phân loại từ hàng hóa đã chọn trên 1 shop
    [Tags]     KOL-15651     pos-api    system     dev       tiktok    copyproduct
    Lấy thông tin hàng hóa cùng ParentItemId                ${parent_item_id_1}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn         ${sku_hh_0}         ${sku_hh_1}         ${sku_hh_2}
    Xóa hàng hóa sao chép tại KV                            ${sku_hh_0}         ${sku_hh_1}         ${sku_hh_2}
    Sao chép nhiều hàng hóa trên sàn theo parent item id    ${tiktok_shop}      ${parent_item_id_1}
    Kiểm tra hàng hóa đã sao chép                           ${item_id_0}        "KvProductSku":"${sku_hh_0}"     "KvProductFullName":"${ten_hh_san_0}"
    Kiểm tra hàng hóa đã sao chép                           ${item_id_1}        "KvProductSku":"${sku_hh_1}"     "KvProductFullName":"${ten_hh_san_1}"
    Kiểm tra hàng hóa đã sao chép                           ${item_id_2}        "KvProductSku":"${sku_hh_2}"     "KvProductFullName":"${ten_hh_san_2}"
    Kiểm tra hàng hóa đã sao tại danh mục hàng hóa          ${ten_hh_kv_1}      "FullName":"${ten_hh_san_0}"    "Code":"${sku_hh_0}"
    ...    "FullName":"${ten_hh_san_1}"    "Code":"${sku_hh_1}"         "FullName":"${ten_hh_san_2}"    "Code":"${sku_hh_2}"

[Tiktok] Check bật đồng bộ SLB Không bật phân bổ SLB sau khi sao chép
    [Tags]    KOL-15663    pos-api    system     dev       tiktok    copyproduct
    #CASE 1, Bật đồng bộ số lượng bán
    Lấy thông tin cấu hình thiết lập            tiktok
    Bật đồng bộ tồn                             tiktok     distribute_multimapping=${True}







