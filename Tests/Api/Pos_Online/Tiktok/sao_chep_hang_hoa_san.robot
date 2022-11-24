*** Settings ***
Resource           Keyword/sao_chep_hang_hoa_san_keyword.robot

Suite Setup        Login qua API
*** Variables ***
${sku_hh_san}               100000
*** Test Cases ***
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
    ## "ParentItemId": "1729443314904238317",




