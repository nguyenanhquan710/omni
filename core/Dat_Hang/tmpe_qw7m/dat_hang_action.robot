*** Settings ***
Library           Selenium2Library
Resource          dat_hang_page.robot
Resource          ../share/constants.robot
Resource          ../share/javascript.robot
Resource          ../share/computation.robot
Resource          ../share/discount.robot
Resource          ../Ban_Hang/banhang_action.robot
Resource          ../API/api_dathang.robot
Resource          ../API/api_danhmuc_hanghoa.robot

*** Keywords ***
Input data to Dat hang form
    [Arguments]    ${input_dh_ma_sp}    ${input_dh_soluong}    ${input_dh_giamoi}    ${input_dh_khachhang}    ${input_dh_khachtt}
    Input data    ${textbox_dh_search_ma_sp}    ${input_dh_ma_sp}
    Press Key    ${textbox_dh_search_ma_sp}    ${ENTER_KEY}
    Input data    ${textbox_dh_soluong}    ${input_dh_soluong}
    Input VND discount for product    ${input_dh_giamoi}
    Input data    ${textbox_dh_search_khachhang}    ${input_dh_khachhang}
    Press Key    ${textbox_dh_search_khachhang}    ${ENTER_KEY}
    Input data    ${textbox_dh_khachtt}    ${input_dh_khachtt}

Get DH thanh tien value
    [Arguments]    ${row_thanhtien}
    ${get_dh_thanhtien_com}    StringFormat.Format String    ${cell_dh_thanhtien}    ${row_thanhtien}
    ${get_dh_thanhtien}    Get Text    ${get_dh_thanhtien_com}
    ${get_dh_thanhtien}    Convert Any To Number    ${get_dh_thanhtien}
    Return From Keyword    ${get_dh_thanhtien}

Get DH tong tien hang value
    Wait Until Element Is Visible    ${cell_dh_tongtienhang}
    ${get_dh_tongtienhang}=    Get Text    ${cell_dh_tongtienhang}
    ${get_dh_tongtienhang}    Convert Any To Number    ${get_dh_tongtienhang}
    Return From Keyword    ${get_dh_tongtienhang}

Input Order info
    [Arguments]    ${input_dh_khachhang}    ${input_dh_khachtt}    ${result_khachcantra}
    Wait Until Page Contains Element    ${textbox_dh_search_khachhang}    1 min
    Wait Until Keyword Succeeds    3 times    10 s    Input data    ${textbox_dh_search_khachhang}    ${input_dh_khachhang}
    Sleep    10s
    Input payment from customer    ${textbox_dh_khachtt}    ${input_dh_khachtt}    ${result_khachcantra}

Delete product in order
    [Arguments]    ${input_ma_hh}
    ${button_xoa_hh}    StringFormat.Format String    ${button_xoa_multi_hh}    ${input_ma_hh}
    Wait Until Page Contains Element    ${button_xoa_hh}    2 mins
    Click Element JS    ${button_xoa_hh}

Get tong tien hang frm UI
    Wait Until Page Contains Element    ${cell_tongtienhang}    2 mins
    ${result_tongtienhang}    Get Text    ${cell_tongtienhang}
    Return From Keyword    ${result_tongtienhang}

Input text to Ghi chu field
    [Arguments]    ${input_ghichu}
    Wait Until Page Contains Element    ${text_ghichu}    2 mins
    Wait Until Keyword Succeeds    3 times    10 s    Input text    ${text_ghichu}    ${input_ghichu}

Update quantity into DH form
    [Arguments]    ${input_ma_hh}    ${input_soluong}
    ${textbox_multi_soluong}    StringFormat.Format String    ${textbox_multi_soluong}    ${input_ma_hh}
    Wait Until Page Contains Element    ${textbox_multi_soluong}    2 mins
    Wait Until Keyword Succeeds    3 times    10 s    Input data    ${textbox_multi_soluong}    ${input_soluong}

Create order with multi products
    [Arguments]    ${input_ma_kh}    ${input_ma_hang1}    ${input_soluong1}    ${input_ma_hang2}    ${input_soluong2}    ${input_ma_hang3}
    ...    ${input_soluong3}    ${input_ma_hang4}    ${input_soluong4}    ${input_ma_hang5}    ${input_soluong5}    ${input_khtt}
    Add new order with multi products    ${input_ma_kh}    ${input_ma_hang1}    ${input_soluong1}    ${input_ma_hang2}    ${input_soluong2}    ${input_ma_hang3}
    ...    ${input_soluong3}    ${input_ma_hang4}    ${input_soluong4}    ${input_ma_hang5}    ${input_soluong5}    ${input_khtt}
