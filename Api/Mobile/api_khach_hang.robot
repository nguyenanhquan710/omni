*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot

*** Variables ***
${endpoint_create_customer}                     /fp/customers?Offline=false&Force=false
${endpoint_get_cus_by_phone}                    /fp/customers?Isactive=true&skip=0&top=25&Orderby=-Id&FindString={}&Includes=TotalInvoiced
*** Keywords ***
Get ID Khách hàng theo số điện thoại Kh
    [Arguments]     ${sdt}
    create session    ss1    ${Endpoint_mobile}   timeout=${timeout}     max_retries=${max_retries}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary      Retailer=${retailer}        Authorization=${bearer}
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    [Return]     ${cus_id}

Get thông tin KH theo số điện thoại
    [Arguments]     ${sdt}      ${inf_detail}=no
    create session    ss1    ${Endpoint_mobile}   timeout=${timeout}     max_retries=${max_retries}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary      Retailer=${retailer}        Authorization=${bearer}    verify=False
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    ${cus_id}    set variable    ${cus_id}[0]
    ${cus_code}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Code
    ${cus_code}    set variable    ${cus_code}[0]
    ${cus_name}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Name
    ${cus_name}    set variable    ${cus_name}[0]
    ${cus_address}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Address
    ${cus_address}      set variable    ${cus_address}[0]
    ${cus_wardname}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].WardName
    ${cus_wardname}      set variable    ${cus_wardname}[0]
    ${cong_no}     jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber==${sdt})].Debt
    ${cong_no}      set variable       ${cong_no}[0]
    ${cus_inf_1}    create list      ${cus_id}    ${cus_code}    ${cus_name}      ${cus_address}      ${cus_wardname}       ${cong_no}
    ${cus_inf}    set variable if     '${inf_detail}'=='no'    ${cus_inf_1}       ${response}
    [Return]     ${cus_inf}

Tạo khách hàng
    [Documentation]     Địa chỉ có đầy đủ khu vực + phường xã liên quan đến LocationId nên cần keyword get LocationId nên key này tạo KH với địa chỉ cố định không thay đổi được
    [Arguments]     ${ten_kh}=random    ${dien_thoai}=random    ${dia_chi}=1A Yết Kiêu
    ${random_name}       generate random string    5    [LETTERS][NUMBERS]
    ${random_number}         generate random string    8    [NUMBERS]
    ${ten_kh}    set variable if    '${ten_kh}'=='random'    KH tao auto ${random_name}    ${ten_kh}
    ${dien_thoai}    set variable if    '${dien_thoai}'=='random'    09${random_number}    ${dien_thoai}
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    ${body}    catenate    {"Cust": "{\\"Address\\":\\"${dia_chi}\\",\\"BranchId\\":${BranchId},\\"Comments\\":\\"\\",\\"ContactNumber\\":\\"${dien_thoai}\\",\\"Facebook\\":\\"\\",\\"Id\\":-1,\\"LocationId\\":243,\\"LocationName\\":\\"Hà Nội - Quận Hoàn Kiếm\\",\\"Name\\":\\"${ten_kh}\\",\\"RetailerId\\":${RetailerId},\\"WardName\\":\\"Phường Trần Hưng Đạo\\"}"}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=UTF-8    #Content-Type=multipart/form-data
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/customers?Offline=false&Force=false    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain    ${response.text}    Thông tin khách hàng được cập nhật thành công
    ${cus_id}    get value from json    ${response.json()}    $.Id
    ${cus_code}    get value from json    ${response.json()}    $.Code
    ${cus_Name}    get value from json    ${response.json()}    $.Name
    ${cus_inf}    create list      ${cus_id}[0]    ${cus_code}[0]    ${cus_Name}[0]     ${dien_thoai}
    log to console    Kh có thông tin ${cus_inf} đã được tạo
    [Return]     ${cus_inf}

Xóa Khách hàng theo ID
    [Arguments]    ${id_kh}
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request     session1    /fp/customers/${id_kh}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain    ${response.text}    Xóa khách hàng
    should contain    ${response.text}    thành công
    log to console      ${response.text}

Sửa thông tin khách hàng theo ID
    [Documentation]     Địa chỉ có đầy đủ khu vực + phường xã liên quan đến LocationId nên cần keyword get LocationId nên key này tạo KH với địa chỉ cố định không thay đổi được
    [Arguments]     ${id_kh}     ${cus_code}      ${cus_Name}      ${dien_thoai}=random
    ${random_number}         generate random string    8    [NUMBERS]
    ${dien_thoai}    set variable if    '${dien_thoai}'=='random'    09${random_number}    ${dien_thoai}
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    ${body}    catenate    {"Cust": "{\\"Address\\":\\"1A Yết Kiêu\\",\\"BranchId\\":${BranchId},\\"Code\\":\\"${cus_code}\\",\\"Comments\\":\\"\\",\\"ContactNumber\\":\\"${dien_thoai}\\",\\"Facebook\\":\\"\\",\\"Id\\":${id_kh},\\"LocationId\\":243,\\"LocationName\\":\\"Hà Nội - Quận Hoàn Kiếm\\",\\"Name\\":\\"${cus_Name}\\",\\"RetailerId\\":${RetailerId},\\"WardName\\":\\"Phường Trần Hưng Đạo\\"}"}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=UTF-8    #Content-Type=multipart/form-data
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/customers?Offline=false&Force=false    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain    ${response.text}    Thông tin khách hàng được cập nhật thành công
    ${cus_id}    get value from json    ${response.json()}    $.Id
    ${cus_code}    get value from json    ${response.json()}    $.Code
    ${cus_Name}    get value from json    ${response.json()}    $.Name
    ${cus_inf}    create list      ${cus_id}[0]    ${cus_code}[0]    ${cus_Name}[0]
    log to console    Thông tin khách hàng được cập nhật thành công
    [Return]     ${cus_inf}

Get công nợ của khách hàng theo sdt
    [Arguments]    ${sdt}
    ${cus_inf}      Get thông tin KH theo số điện thoại     ${sdt}
    set test variable    ${cong_no}       ${cus_inf}[5]
    [Return]    ${cong_no}

Get thông tin công nợ của khách hàng
    [Arguments]    ${sdt}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${cus_id}       Get ID Khách hàng theo số điện thoại Kh      ${sdt}
    ${cus_id}       set variable    ${cus_id}[0]
    ${headers}    Create Dictionary      Retailer=${Retailer}        Authorization=${bearer}    verify=False
    create session    ss1    ${Endpoint_mobile}   timeout=${timeout}
    ${response}    GET REQUEST    ss1    /fp/customers/${cus_id}/debt?GroupCode=1&skip=0&top=20    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}
