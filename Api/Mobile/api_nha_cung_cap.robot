*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Resource          api_dang_nhap.robot

*** Variables ***
*** Keywords ***
Lấy thông tin lịch sử nhập hàng
    [Arguments]    ${search_key}    #    ${search_key} = thông tin nhà cung cấp
    ${response}    Lấy thông tin nhà cung cấp     ${search_key}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}        verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/suppliers/${supplier_id}/transactionhistory?skip=0&top=20    headers=${headers}    allow_redirects=true
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    log     ${response}
    [Return]     ${response}

Lấy thông tin công nợ nhà cung cấp theo mã nhập hàng
    [Arguments]    ${search_key}    ${ma_nh_hang}
    ${response}    Lấy thông tin nhà cung cấp     ${search_key}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}        verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/suppliers/${supplier_id}/debt?GroupCode=1&skip=0&top=20    headers=${headers}    allow_redirects=true
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    ${data}    get value from json       ${response.json()}    $..Data[?(@.DocumentCode=='${ma_nh_hang}')]
    log     ${data}[0]
    [Return]     ${data}[0]

Lấy thông tin công nợ nhà cung cấp
    [Arguments]    ${search_key}    #${ten_ncc}
    ${response}    Lấy thông tin nhà cung cấp     ${search_key}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}        verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/suppliers/${supplier_id}/debt?GroupCode=1&skip=0&top=20    headers=${headers}    allow_redirects=true
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Xóa nhà cung cấp
    [Arguments]     ${search_key}    # TÊN HOẶC SỐ ĐIỆN THOẠI NCC
    ${response}    Lấy thông tin nhà cung cấp     ${search_key}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}        verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete     session1    /fp/suppliers/${supplier_id}    headers=${headers}    allow_redirects=true
    log    ${response.text}
    Log    ${response.request.body}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}    thành công
    log to console     Xóa nhà cung cấp ${search_key} thành công
    [Return]     ${response}

Kiểm tra nhà cung cấp đã được tạo
    [Arguments]     ${search_key}    # TÊN HOẶC SỐ ĐIỆN THOẠI NCC
    ${response}    Lấy thông tin nhà cung cấp     ${search_key}
    ${supplier_code}    set variable     ${response.json()['Data'][0]['Code']}
    ${supplier_id}    set variable     ${response.json()['Data'][0]['Id']}
    [Return]     ${supplier_id}    ${supplier_code}

Lấy thông tin nhà cung cấp
    [Arguments]     ${search_key}     #${ten_nha_cc}    #có thể thay bằng số đt
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    /fp/suppliers?SupplierKey=${search_key}
    log    ${response.text}
    Log    ${response.request.body}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Tạo nhà cung cấp mới
    [Arguments]    ${ten_nha_cc}     ${ma_ncc}=${EMPTY}     ${dia_chi}=${EMPTY}     ${Email}=${EMPTY}     ${ma_ncc}=${EMPTY}     ${Company}=${EMPTY}
    ${phone_num}    generate random string     8     0123456789
    ${body}    set variable     {"Supplier":{"RetailerId":${RetailerId},"Id":0,"BranchId":${BRANCH_ID},"Phone":"03${phone_num}","Code":"${ma_ncc}","Address":"${dia_chi}","Comment":"","Name":"${ten_nha_cc}","Email":"${Email}","Company":"${Company}"}}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Post request    session1    /fp/suppliers    data=${body}
    log    ${response.text}
    Log    ${response.request.body}
    Should Be Equal As Strings    ${response.status_code}    200