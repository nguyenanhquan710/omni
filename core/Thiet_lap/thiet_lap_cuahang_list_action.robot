*** Settings ***
Library           Selenium2Library
Resource          nguoidung_list_page.robot
Resource          ../share/constants.robot
Resource          thiet_lap_cuahang_list_page.robot
Resource           ../common_key.robot
*** Variables ***
${thiet_lap_cua_hang}    https://autotmdt59910.kvpos.com:59923/man/#/PosParameter#tab-product
*** Keywords ***

ON tu dong lien ket hang hoa khi trung SKU LZD
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...    ${xpath_shop} links xpath của shop ví dụ //div[@class="ng-binding"][text()="QUẦN ÁO BABY"]
    ...    cách sử dụng    | check ON tu dong lien ket hang hoa khi trung SKU |  //div[@class="ng-binding"][text()="QUẦN ÁO BABY"] |
    [Arguments]    ${xpath_shop}
    go to      ${thiet_lap_cua_hang}
    wait until element is enabled and click element    ${tlch-LZD}
    wait until element is enabled and click element    ${xpath_shop}
    sleep    1s
    ${GET_auto_link_if_same_sku_ON}    get element count    ${auto_link_if_same_sku_ON}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${auto_link_if_same_sku_ON}
    sleep    1s
    click element   ${save_update_connection_LDZ}
    sleep    3s


OFF tu dong lien ket hang hoa khi trung SKU LZD
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...    ${xpath_shop} links xpath của shop ví dụ //div[@class="ng-binding"][text()="QUẦN ÁO BABY"]
    ...    cách sử dụng    | check ON tu dong lien ket hang hoa khi trung SKU | //div[@class="ng-binding"][text()="QUẦN ÁO BABY"] |
    [Arguments]    ${xpath_shop}
    go to      ${thiet_lap_cua_hang}
    wait until element is enabled and click element    ${tlch-LZD}
    wait until element is enabled and click element    ${xpath_shop}
    sleep    1s
    ${GET_auto_link_if_same_sku_off}    get element count    ${auto_link_if_same_sku_off}
    run keyword if    '${GET_auto_link_if_same_sku_off}'=='1'    click element     ${auto_link_if_same_sku_OFF}
    sleep    1s
    click element   ${save_update_connection_LDZ}
    sleep    3s


tim kiem danh sach hang lien ket
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}    ${seller_SKU}    ${reload_page}==y
    [Documentation]    Điền tên kênh bán, ví dụ Lazada, tên shop ví dụ QUẦN ÁO BABY, tên seller_sku trên sàn ví dụ 123456,
     ...    keyword trả về két quả là text tìm thấy sau khi tỉm mặt hàng ví dụ 	${result_search} = GẤU BÔNG MINI 6397581985 - 123456
     ...    gấu bông mini 123456 - Giá: 200,000 - Tồn: 0 - KH đặt: 0
     ...    ex: ${result}    tim kiem danh sach hang lien ket    Lazada    QUẦN ÁO BABY    123456
    go to      ${thiet_lap_cua_hang}
    wait until element is enabled and click element    //*[@id="tab-${ten_kenh_ban}"]/span[2]
    run keyword if    '${ten_shop}'=='KiotViet'   wait until element is enabled and click element    //*[@id="lazadas"]/div[2]/table/tbody/tr[3]/td[2]/div[3]/a
    ...    ELSE    wait until element is enabled and click element    //div[@class="ng-binding"][text()="${ten_shop}"]//a
    wait until element is enabled    ${tlch_danh_sach_hang_lien_ket}
    sleep    2s
    run keywords    input text    ${textbox_timtheo_mahh_shopee_lzd}    ${seller_SKU}    AND    Press Keys    ${textbox_timtheo_mahh_shopee_lzd}    ENTER
    sleep    2s
    ${result_search}    get text    ${tlch_table_role_return}
    run keyword if   '${reload_page}'=='y'   reload page
    [Return]    ${result_search}

Go to Thiet lap SMS - Email
    Wait Until Page Contains Element    ${domain_doitac}    30s
    Click Element    ${domain_doitac}
    Wait Until Page Contains Element    ${button_sms_email_chi_tiet}    30s
    Click Element    ${button_sms_email_chi_tiet}

Go to tab Tin nhan Zalo
    Go to Thiet lap SMS - Email
    Wait Until Page Contains Element    ${tab_tin_nhan_zalo}    30s
    Click Element    ${tab_tin_nhan_zalo}

Input data in popup ZOA offcial
    [Arguments]    ${zalo_acc}    ${zalo_pass}
    Wait Until Page Contains Element    ${textbox_sdt_zalo}    30s
    Input Text    ${textbox_sdt_zalo}    ${zalo_acc}
    Input Text    ${textbox_mk_zalo}    ${zalo_pass}
    Click Element    ${button_dangnhap_voi_mk}
    Wait Until Page Contains Element    ${checkbox_dong_y_ql_ZOA}    1 min
    Click Element    ${checkbox_dong_y_ql_ZOA}
    Click Element    ${button_cho_phep}

Go to Tiki integration
    Go to any thiet lap    ${button_thieplap_cuahang}
    Wait Until Page Contains Element    ${button_tiki}    30s
    Click Element    ${button_tiki}

Open popup Lien ket hang hoa Tiki
    Wait Until Page Contains Element    ${button_mo_popup_lienket_hh_tiki}    30s
    Wait Until Keyword Succeeds    5x    1s     Click Element    ${button_mo_popup_lienket_hh_tiki}

Mapping product with Tiki
    [Arguments]     ${input_ma_hh}    ${input_ma_hh_tiki}
    Wait Until Page Contains Element    ${textbox_timtheo_mahh_tiki}    30s
    Input data      ${textbox_timtheo_mahh_tiki}    ${input_ma_hh_tiki}
    Sleep    2s
    Wait Until Page Contains Element    ${button_chonhang_lienket}    30s
    Wait Until Keyword Succeeds    3 times    2s   Click Element    ${button_chonhang_lienket}
    Input data      ${textbox_chonhang_lienket_kv}      ${input_ma_hh}

Delete mapping product with Tiki
    [Arguments]       ${input_ma_hh_tiki}
    Wait Until Page Contains Element    ${textbox_timtheo_mahh_tiki}    30s
    Input data      ${textbox_timtheo_mahh_tiki}    ${input_ma_hh_tiki}
    Sleep    1s
    Wait Until Page Contains Element    ${button_huy_lienket_hh_tiki}    30s
    Wait Until Keyword Succeeds    3 times    2s    Click Element    ${button_huy_lienket_hh_tiki}

Go to Shopee integration
    Go to any thiet lap    ${button_thieplap_cuahang}
    Wait Until Page Contains Element    ${button_shopee}    30s
    Click Element    ${button_shopee}

Open popup Lien ket hang hoa Shopee
    Wait Until Page Contains Element    ${button_mo_popup_lienket_hh_shopee}    30s
    Wait Until Keyword Succeeds    5x    1s    Click Element    ${button_mo_popup_lienket_hh_shopee}

Mapping product with Shopee
    [Arguments]     ${input_ma_hh}    ${input_ma_hh_shopee}
    Wait Until Page Contains Element    ${textbox_timtheo_mahh_shopee_lzd}    30s
    Input data      ${textbox_timtheo_mahh_shopee_lzd}    ${input_ma_hh_shopee}
    Sleep    2s
    Wait Until Page Contains Element    ${button_chonhang_lienket}    30s
    Wait Until Keyword Succeeds    3 times    2s   Click Element    ${button_chonhang_lienket}
    Input data      ${textbox_chonhang_lienket_kv}      ${input_ma_hh}

Delete mapping product with Shopee or Lazada
    [Arguments]       ${input_ma_hh_shopee}
    Wait Until Page Contains Element    ${textbox_timtheo_mahh_shopee_lzd}    30s
    Click Element    ${textbox_timtheo_mahh_shopee_lzd}
    Wait Until Page Contains Element    ${textbox_timtheo_mahh_shopee_lzd}    30s
    Input data      ${textbox_timtheo_mahh_shopee_lzd}    ${input_ma_hh_shopee}
    Sleep    1s
    Wait Until Page Contains Element    ${button_huy_lienket_hh_tiki}    30s
    Wait Until Keyword Succeeds    3 times    2s    Click Element    ${button_huy_lienket_hh_tiki}

Go to Lazada integration
    Go to any thiet lap    ${button_thieplap_cuahang}
    Wait Until Page Contains Element    ${button_lazada}    30s
    Click Element    ${button_lazada}
    #Wait Until Page Contains Element    ${button_ok_thongbao_lazada}      15s

Open popup Lien ket hang hoa Lazada
    #Wait Until Keyword Succeeds    5x    1s     Click Element    ${button_ok_thongbao_lazada}
    Wait Until Page Contains Element    ${button_mo_popup_lienket_hh_lazada}    30s
    Wait Until Keyword Succeeds    5x    1s     Click Element    ${button_mo_popup_lienket_hh_lazada}

Go to Sendo integration
    Go to any thiet lap    ${button_thieplap_cuahang}
    Wait Until Page Contains Element    ${button_sendo}    30s
    Wait Until Keyword Succeeds    5x    1s     Click Element    ${button_sendo}

Open popup Lien ket hang hoa Sendo
    Wait Until Page Contains Element    ${button_mo_popup_lienket_hh_sendo}    30s
    Wait Until Keyword Succeeds    5x    1s     Click Element    ${button_mo_popup_lienket_hh_sendo}

Mapping product with Sendo
        [Arguments]     ${input_ma_hh}    ${input_ma_hh_sendo}
        Wait Until Page Contains Element    ${textbox_timtheo_mahh_sendo}    20s
        Input data      ${textbox_timtheo_mahh_sendo}    ${input_ma_hh_sendo}
        Sleep    2s
        Wait Until Page Contains Element    ${button_chonhang_lienket}    30s
        Wait Until Keyword Succeeds    3 times    2s   Click Element    ${button_chonhang_lienket}
        Input data      ${textbox_chonhang_lienket_kv}      ${input_ma_hh}

Delete mapping product with Sendo
        [Arguments]       ${input_ma_hh_sendo}
        Wait Until Page Contains Element    ${textbox_timtheo_mahh_sendo}    30s
        Input data      ${textbox_timtheo_mahh_sendo}    ${input_ma_hh_sendo}
        Sleep    1s
        Wait Until Page Contains Element    ${button_huy_lienket_hh_sendo}    30s
        Wait Until Keyword Succeeds    3 times    2s    Click Element    ${button_huy_lienket_hh_sendo}
