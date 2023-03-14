*** Settings ***
Resource           khuyen_mai_lodate_kw.robot

Suite Setup        Run keywords     Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}
*** Variables ***
*** Test Cases ***
Check Khuyến mại Mua hàng giảm giá hàng lô. Với hàng được tặng là 1 hàng hóa cụ thể
    [Tags]     KOL-18749     fb-pos-api      system      dev    live
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_1}       ${ten_hh_lodate_1}          ten_lo=Lô A
    Kiểm tra hàng hóa lodate KV đã được tạo             ${ma_hh_lodate_2}       ${ten_hh_lodate_2}          ten_lo=Lô A
    Kiểm tra chương trình khuyến mãi KOL-18749 hợp lệ                           ${campaign_name_18749}      ${campaign_code_18749}
    Tạo hóa đơn với chương trình khuyến mại KOL-18749       ${social_id}        ${page_id}                  ${campaign_code_18749}
    ...                                                 ${ma_hh_lodate_1}       ${ma_hh_lodate_2}           2
    Kiểm tra thông tin hóa đơn                          ${ma_hoa_don}           "DiscountRatio":10          ${ma_hh_lodate_1}       ${ma_hh_lodate_2}

Check CTKM hóa đơn giảm giá hàng với hàng km có nhiều dòng
    [Arguments]    KOL-18749     fb-pos-api      system      dev    live


Check khuyến mại mua hàng tặng hàng và thêm dòng cho hàng KM
#    [Tags]    KOL-18697
    Kiểm tra chương trình khuyến mại theo hình thức mua hàng tặng hàng đã tồn tại    test 123456
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại
