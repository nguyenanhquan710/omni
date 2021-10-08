*** Settings ***
Library           Selenium2Library
Library           String
Resource          nguoidung_list_page.robot
Resource          ../share/constants.robot
Resource          thiet_lap_cuahang_list_page.robot
Resource           ../common_key.robot
*** Variables ***
${thiet_lap_cua_hang}    https://autotmdt59910.kvpos.com:59923/man/#/PosParameter#tab-product

${xpath_shop_var}    //div[@ng-show="dataItem.IdentityKey && dataItem.IsActive"][text()='{}']
*** Keywords ***
ON tu dong lien ket hang hoa khi trung SKU
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa bật thì bật lại
    ...    NOTE: không viết tắt tên gian hàng ví dụ LZD= lazada, SD, TK= tiki
    ...    ${ten_shop} ${ten_shop} VIẾT ĐÚNG CHÍNH TẢ shop ví dụ
    ...    cách sử dụng    | ON tu dong lien ket hang hoa khi trung sku |    sendo   | Kiotviet2021 |
    [Arguments]    ${kenh_ban}    ${ten_shop}
    go to      ${thiet_lap_cua_hang}
    ${kenh_ban}    convert to lower case    ${kenh_ban}
    wait until element is enabled      //*[@id="tab-${kenh_ban}"]    timeout=2m
    wait until element is enabled and click element    //*[@id="tab-${kenh_ban}"]
    ${xpath_shop}     replace string using regexp    ${xpath_shop_var}    '{}'    "${ten_shop}"
    wait until element is enabled and click element    ${xpath_shop}
    ${kenh_ban}    convert to title case    ${kenh_ban}
    wait until element is enabled     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=10s
    SLEEP    2S
    ${GET_auto_link_if_same_sku_ON}    get element count    ${auto_link_if_same_sku_ON}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${auto_link_if_same_sku_ON}
    sleep    2s
    click element   //a[@ng-click="vm.preSave${kenh_ban}()"]

    wait until element is not visible     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=1m

OFF tu dong lien ket hang hoa khi trung SKU
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng  kiểm tra đã bật tự động mapping khi trùng SKU và mã hàng -> nếu chưa tắt thì tắt
    ...     NOTE: không viết tắt tên gian hàng ví dụ LZD= lazada, SD, TK= tiki
    ...    ${ten_shop} VIẾT ĐÚNG CHÍNH TẢ shop ví dụ  | OFF tu dong lien ket hang hoa khi trung sku |    sendo   | Kiotviet2021 |
    ...    cách sử dụng    | OFF tu dong lien ket hang hoa khi trung sku |    sendo   | Kiotviet2021 |
    [Arguments]    ${kenh_ban}    ${ten_shop}
    go to      ${thiet_lap_cua_hang}
    ${kenh_ban}    convert to lower case    ${kenh_ban}
    wait until element is enabled and click element    //*[@id="tab-${kenh_ban}"]
    ${xpath_shop}     replace string using regexp    ${xpath_shop_var}    '{}'    "${ten_shop}"
    wait until element is enabled and click element    ${xpath_shop}
    ${kenh_ban}    convert to title case    ${kenh_ban}
    wait until element is enabled     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=10s
    sleep    1s
    ${GET_auto_link_if_same_sku_off}    get element count    ${auto_link_if_same_sku_off}
    run keyword if    '${GET_auto_link_if_same_sku_off}'=='1'    click element     ${auto_link_if_same_sku_OFF}
    sleep    1s
    click element    //a[@ng-click="vm.preSave${kenh_ban}()"]
    sleep    3s
    wait until element is not visible     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=1m


On xoa lien ket hang hoa neu ma hang - SKU thay doi
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động xoá liên kết nếu  SKU và mã hàng thay đổi-> nếu chưa bật thì bật lại
    ...    ${ten_shop} VIẾT ĐÚNG CHÍNH TẢ shop ví dụ  | On xoa lien ket hang hoa neu ma hang - SKU thay doi |    sendo   | Kiotviet2021 |
    ...    cách sử dụng    | On xoa lien ket hang hoa neu ma hang - SKU thay doi |    sendo   | Kiotviet2021 |
    [Arguments]    ${kenh_ban}    ${ten_shop}
    go to      ${thiet_lap_cua_hang}
    ${kenh_ban}    convert to lower case    ${kenh_ban}
    wait until element is enabled and click element    //*[@id="tab-${kenh_ban}"]
    ${xpath_shop}     replace string using regexp    ${xpath_shop_var}    '{}'    "${ten_shop}"
    wait until element is enabled and click element    ${xpath_shop}
    ${kenh_ban}    convert to title case    ${kenh_ban}
    wait until element is enabled     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=10s
    sleep    1s
    ${GET_PATH}    get element count    ${delete_link_if_SKU_code_changed_ON}
    run keyword if    '${GET_PATH}'=='1'    click element    ${delete_link_if_SKU_code_changed_ON}
    run keyword if    '${GET_PATH}'=='1'    wait until element is enabled and click element     ${btn_close_yes_no_delete_link_if_SKU_code_changed}
    click element    //a[@ng-click="vm.preSave${kenh_ban}()"]
    sleep    2s
    wait until element is not visible     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=1m
OFF xoa lien ket hang hoa neu ma hang - SKU thay doi
    [Documentation]
    ...    y/c: đăng nhập thành công autotmdt59910
    ...    Step 1: tại thiết lập cửa hàng LZD kiểm tra đã bật tự động xoá liên kết nếu  SKU và mã hàng thay đổi -> nếu chưa tắt thì tắt
    ...    ${ten_shop} VIẾT ĐÚNG CHÍNH TẢ shop ví dụ  | OFF xoa lien ket hang hoa neu ma hang - SKU thay doi |    sendo   | Kiotviet2021 |
    ...    cách sử dụng    | OFF xoa lien ket hang hoa neu ma hang - SKU thay doi |    sendo   | Kiotviet2021 |
    [Arguments]    ${kenh_ban}    ${ten_shop}
    go to      ${thiet_lap_cua_hang}
    ${kenh_ban}    convert to lower case    ${kenh_ban}
    wait until element is enabled and click element    //*[@id="tab-${kenh_ban}"]
    ${xpath_shop}     replace string using regexp    ${xpath_shop_var}    '{}'    "${ten_shop}"
    wait until element is enabled and click element    ${xpath_shop}
    ${kenh_ban}    convert to title case    ${kenh_ban}
    wait until element is enabled     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=10s
    sleep    1s
    ${GET_PATH}    get element count    ${delete_link_if_SKU_code_changed_OFF}
    run keyword if    '${GET_PATH}'=='1'    click element    ${delete_link_if_SKU_code_changed_OFF}
    sleep    1s
#
    click element    //a[@ng-click="vm.preSave${kenh_ban}()"]
    sleep    2s
    wait until element is not visible     //a[@ng-click="vm.preSave${kenh_ban}()"]    timeout=1m


tim kiem danh sach hang lien ket
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}    ${seller_SKU}    ${reload_page}=n
    [Documentation]    Điền tên kênh bán, ví dụ Lazada, tên shop ví dụ QUẦN ÁO BABY, tên seller_sku trên sàn ví dụ 123456,
     ...    keyword trả về két quả là text tìm thấy sau khi tỉm mặt hàng ví dụ 	${result_search} = GẤU BÔNG MINI 6397581985 - 123456
     ...    gấu bông mini 123456 - Giá: 200,000 - Tồn: 0 - KH đặt: 0
     ...    ex: ${result}    tim kiem danh sach hang lien ket    Lazada    QUẦN ÁO BABY    123456
    go to      ${thiet_lap_cua_hang}
    ${ten_kenh_ban}    convert to lower case    ${ten_kenh_ban}
    wait until element is enabled    //*[@id="tab-${ten_kenh_ban}"]    timeout=1m
    wait until element is enabled and click element    //*[@id="tab-${ten_kenh_ban}"]
    run keyword if    '${ten_shop}'=='KiotViet'   wait until element is enabled and click element    //*[@id="${ten_kenh_ban}s"]/div[2]/table/tbody/tr[3]/td[2]/div[3]/a
    ...    ELSE IF    '${ten_shop}'=='KiotvietTest' or '${ten_kenh_ban}'=='tiki'    wait until element is enabled and click element    //*[@id="${ten_kenh_ban}s"]//div[3]/a
    ...    ELSE IF    '${ten_kenh_ban}'=='shopee'    wait until element is enabled and click element    //*[@id="${ten_kenh_ban}s"]//div[4]/a
    ...    ELSE    wait until element is enabled and click element    //div[@class="ng-binding"][text()="${ten_shop}"]//a
    wait until element is enabled    ${tlch_danh_sach_hang_lien_ket}
    sleep    2s
    run keywords    input text    ${textbox_timtheo_mahh_shopee_lzd}    ${seller_SKU}    AND    Press Keys    ${textbox_timtheo_mahh_shopee_lzd}    ENTER
    sleep    3s
    ${result_search}    get text    ${tlch_table_role_return}
    run keyword if  '${reload_page}'=='n'  click element    ${close_danh_sach_hang_lk_btn}
    sleep    2s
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
