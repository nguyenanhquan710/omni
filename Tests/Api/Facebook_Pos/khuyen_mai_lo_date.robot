*** Settings ***
Resource           khuyen_mai_lodate_kw.robot
Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}

*** Variables ***
${campaign_name_18749}          KM hàng hóa lodate
${campaign_code_18749}          KM00018749
${social_id}     4121865921197502
${page_id}      101837475110575
${ma_hh_lodate_1}           18749ATYDFBPOS
${ten_hh_lodate_1}          18749 hàng lo date mua fb-pos-api
${ma_hh_lodate_2}           187490000FBPOS
${ten_hh_lodate_2}          18749 hàng lo date Khuyến mại fb-pos-api
*** Test Cases ***
Check Khuyến mại Mua hàng giảm giá hàng lô. Với hàng được tặng là 1 hàng hóa cụ thể
    [Tags]     KOL-18749     fb-pos-api      system      dev    live
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_1}       ${ten_hh_lodate_1}          ten_lo=Lô A
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_2}       ${ten_hh_lodate_2}          ten_lo=Lô A
    Kiểm tra chương trình khuyến mãi KOL-18749 hợp lệ                           ${campaign_name_18749}      ${campaign_code_18749}
    Tạo hóa đơn với chương trình khuyến mại KOL-18749       ${social_id}        ${page_id}                  ${campaign_code_18749}
    ...                                                 ${ma_hh_lodate_1}       ${ma_hh_lodate_2}           2
    Kiểm tra thông tin hóa đơn                          ${ma_hoa_don}           "DiscountRatio":10          ${ma_hh_lodate_1}       ${ma_hh_lodate_2}