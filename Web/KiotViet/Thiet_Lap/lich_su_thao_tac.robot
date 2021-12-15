*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Lịch sử thao tác'
    go to   ${url_lich_su_thao_tac}
    wait until page finish loading

Tìm kiếm nội dung trên 'Lịch sử thao tác'
    [Arguments]    ${noi_dung_tim_kiem}
    Wait Element And Input Text         ${textbox_tim_kiem}    ${noi_dung_tim_kiem}
    press keys                          ${textbox_tim_kiem}    ENTER
    wait until page finish loading

Lấy thông tin cột nhân viên
    [Documentation]      số lượng là số lượng dòng muốn lấy thông tin. ví dụ lấy thông tin nhân viên của 5 dòng đầu tiên
    [Arguments]    ${so_luong}
    ${lenght}    evaluate    ${so_luong}+1
    @{nhan_vien}    create list
    FOR    ${i}    IN RANGE    1    ${lenght}    1
        ${table_line_chuc_nang}    replace string using regexp    ${table_nhan_vien}     {}    [${i}]
        ${tt_nhan_vien}    wait element and get text    ${table_line_chuc_nang}
        append to list    ${nhan_vien}    ${tt_nhan_vien}
    END
    [Return]   ${nhan_vien}

Lấy thông tin cột Chức năng
    [Documentation]    số lượng là số lượng dòng muốn lấy thông tin. ví dụ lấy thông tin cột chức năng của 5 dòng đầu tiên
    [Arguments]    ${so_luong}
    ${lenght}    evaluate    ${so_luong}+1
    @{chuc_nang}    create list
    FOR    ${i}    IN RANGE    1    ${lenght}    1
        ${table_line_chuc_nang}    replace string using regexp    ${table_chuc_nang}    {}    [${i}]
        ${tt_nhan_vien}    wait element and get text    ${table_line_chuc_nang}
        append to list    ${chuc_nang}    ${tt_nhan_vien}
    END
    [Return]   ${chuc_nang}

Lấy thông tin cột thời gian
    [Documentation]    số lượng là số lượng dòng muốn lấy thông tin. ví dụ lấy thông tin cột thời gian của 5 dòng đầu tiên
    [Arguments]    ${so_luong}
    ${lenght}    evaluate    ${so_luong}+1
    @{thoi_gian}    create list
     FOR    ${i}    IN RANGE    1    ${lenght}    1
        ${table_line_thoi_gian}    replace string using regexp    ${table_thoi_gian}    {}    [${i}]
        ${tt_nhan_vien}    wait element and get text    ${table_line_thoi_gian}
        append to list    ${thoi_gian}    ${tt_nhan_vien}
    END
    [Return]   ${thoi_gian}

Lấy thông tin nội dung chi tiết
    [Arguments]    ${so_luong}
    ${lenght}    evaluate    ${so_luong}*2+1
    @{noi_dung}    create dictionary
    FOR    ${i}    IN RANGE    1    ${lenght}    2
        ${table_line_chuc_nang}    replace string using regexp    ${table_chuc_nang}    {}    [${i}]
        ${i+}    evaluate    ${i}+1
        ${table_line_noi_dung_chi_tiet}     replace string using regexp    ${table_noi_dung_chi_tiet}    {}    [${i+}]
        run keyword if    '${lenght}'!='3'   click element    ${table_line_chuc_nang}
        sleep    1s
        ${chi_tiet1}    get text   ${table_line_noi_dung_chi_tiet}
        ${chi_tiet2}    get text   ${table_chi_tiet_only}
        ${chi_tiet}    set variable if    '${lenght}'=='3'    ${chi_tiet2}    ${chi_tiet1}
        append to list    ${noi_dung}    ${chi_tiet}
    END
    log    ${noi_dung}
    [Return]    ${noi_dung}

Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên
    [Arguments]    ${ten_nhan_vien}
    ${table_inf}    wait element and get text     ${table_thong_tin}
    LOG     ${table_inf}
    ${so_luong}    get regexp matches    ${table_inf}    ${ten_nhan_vien}
    ${lenght}    get length    ${so_luong}
    ${nhan_vien}    Lấy thông tin cột nhân viên    ${lenght}
    ${chuc_nang}    Lấy thông tin cột Chức năng    ${lenght}
    ${thoi_gian}    Lấy thông tin cột thời gian    ${lenght}
    ${noi_dung}     Lấy thông tin nội dung chi tiết    ${lenght}
    @{noi_dung_bang_lstt}    create dictionary
    FOR    ${i}    IN RANGE    ${lenght}
        ${table_info}    create list    ${nhan_vien}[${i}]    ${chuc_nang}[${i}]    ${thoi_gian}[${i}]    ${noi_dung}[${i}]
        log    ${table_info}
        append to list    ${noi_dung_bang_lstt}    ${table_info}
    END
    log    ${noi_dung_bang_lstt}
    [Return]    ${noi_dung_bang_lstt}

*** Variables ***
${url_lich_su_thao_tac}                             https://autotmdt59910.kvpos.com:59923/man/#/AuditTrail
${textbox_tim_kiem}                                 //input[@placeholder="Nhập từ khóa"]
${table_thong_tin}                                  //table[@role="treegrid"]
${table_chuc_nang}                                  //*[@id="grdLogs"]//tr{}/td[3]      # dòng chứa thông tin được lưu lại trên lịch sử thao tác
${table_noi_dung_chi_tiet}                          //*[@id="grdLogs"]//tr{}/td[2]//div[@id="tblInfo"]
${table_chi_tiet_only}                              //*[@id="tblInfo"]
${table_nhan_vien}                                  //*[@id="grdLogs"]/div[2]//tr{}/td[2]
${table_thoi_gian}                                  //*[@id="grdLogs"]/div[2]//tr{}/td[4]