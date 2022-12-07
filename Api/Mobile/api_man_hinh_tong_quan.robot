*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           DateTime
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           ../../Common/Lib/url_encode.py
Resource          api_dang_nhap.robot
*** Variables ***
*** Keywords ***
Lấy thông tin dashboards analysis todo-work
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    ${body}    set variable    {"branchId":"${BranchId}","CreatedAtEnd":1656435599,"CreatedAtStart":1651165200,"platform":"ShopeeOrder,KvOrder"}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    POST request    session1    /analysis/todo-work    headers=${headers}    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${resolved}    get value from json    ${response.json()}    $.data.resolved
    ${unresolved}    get value from json    ${response.json()}    $.data.unresolved
    [Return]    ${unresolved}[0]    ${resolved}[0]

Lấy thông tin dashboards summary
    [Arguments]     ${bo_loc}=Hôm nay
    [Documentation]    ${bo_loc}  = BỘ LỌC tùy chọn các giá trị Hôm nay, Hôm qua, Tuần này, Tuần trước, Tháng này, tháng trước ...
    ...    Chỉ chọn bộ lọc của Hôm nay, Hôm qua, 7 ngày qua => vì các bộ lọc còn lại chưa code được
    ${to_day}    get time
    ${to_day_new}    url encode     ${to_day}
    ${EndDate}    replace string    ${to_day_new}    +    T
    ${StartDate}    convert date    	${to_day}    result_format=%Y-%m-%d
    ${hom_qua}    subtract time from date    ${to_day}    1day    result_format=%Y-%m-%d
    ${7ngay_qua}    subtract time from date    ${to_day}    7 days    result_format=%Y-%m-%d
    ${uri_hom_qua}    set variable    /fp/dashboards/summary?BranchIds=${BranchId}&StartDate=${hom_qua}T00%3A00%3A00&EndDate=${hom_qua}T23%3A59%3A59
    ${uri_hom_nay}    set variable    /fp/dashboards/summary?BranchIds=${BranchId}&StartDate=${StartDate}T00%3A00%3A00&EndDate=${EndDate}
    ${uri_7ngay_qua}    set variable     /fp/dashboards/summary?BranchIds=${BranchId}&StartDate=${7ngay_qua}T00%3A00%3A00&EndDate=${StartDate}T23%3A59%3A59
    ${uri_bo_loc}    set variable if     '${bo_loc}'=='Hôm nay'    ${uri_hom_nay}
                    ...    '${bo_loc}'=='Hôm qua'    ${uri_hom_qua}
                    ...    '${bo_loc}'=='7 ngày qua'    ${uri_7ngay_qua}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${uri_bo_loc}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response.json()}

Lấy thông tin dashboards product
    [Arguments]     ${bo_loc}=Hôm nay
    [Documentation]    ${bo_loc}  = BỘ LỌC tùy chọn các giá trị Hôm nay, Hôm qua, Tuần này, Tuần trước, Tháng này, tháng trước ...
    ...    Chỉ chọn bộ lọc của Hôm nay, Hôm qua, 7 ngày qua => vì các bộ lọc còn lại chưa code được
    ${to_day}    get time
    ${to_day_new}    url encode     ${to_day}
    ${EndDate}    replace string    ${to_day_new}    +    T
    ${StartDate}    convert date    	${to_day}    result_format=%Y-%m-%d
    ${hom_qua}    subtract time from date    ${to_day}    1day    result_format=%Y-%m-%d
    ${7ngay_qua}    subtract time from date    ${to_day}    7 days    result_format=%Y-%m-%d
    ${uri_hom_qua}    set variable    /fp/dashboards/product?BranchIds=${BranchId}&StartDate=${hom_qua}T00%3A00%3A00&EndDate=${hom_qua}T23%3A59%3A59
    ${uri_hom_nay}    set variable    /fp/dashboards/product?BranchIds=${BranchId}&StartDate=${StartDate}T00%3A00%3A00&EndDate=${EndDate}
    ${uri_7ngay_qua}    set variable     /fp/dashboards/product?BranchIds=${BranchId}&StartDate=${7ngay_qua}T00%3A00%3A00&EndDate=${StartDate}T23%3A59%3A59
    ${uri_bo_loc}    set variable if     '${bo_loc}'=='Hôm nay'    ${uri_hom_nay}
                    ...    '${bo_loc}'=='Hôm qua'    ${uri_hom_qua}
                    ...    '${bo_loc}'=='7 ngày qua'    ${uri_7ngay_qua}
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    ${uri_bo_loc}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response.json()}

Lấy thông tin analysis user-statistic
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_kiotapi}    headers=${headers}   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /analysis/user-statistic    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${RetailerId}    get value from json    ${response.json()}    $.data.RetailerId
    ${UserId}    get value from json    ${response.json()}    $.data.UserId
    [Return]    ${RetailerId}[0]    ${UserId}[0]