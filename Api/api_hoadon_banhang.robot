*** Settings ***
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library           String
Library           StringFormat
Library           JSONLibrary
Library           DateTime
Resource          ../Common/Lib/computation.robot
Resource          api_access.robot
Resource          api_khachhang.robot
Resource          api_danhmuc_hanghoa.robot
Resource          api_mhbh.robot
Resource          ../Common/Lib/comparasion.robot
Resource          api_khachhang.robot
Resource          ../Common/Lib/common_keywords.robot

*** Variables ***
${endpoint_invoice_detail}    /invoices/{0}?Includes=TotalQuantity&Includes=Order&Includes=User&Includes=SoldBy&Includes=Return&Includes=Payments&Includes=Customer&Includes=PriceBook&Includes=InvoicePromotions&Includes=InvoiceOrderSurcharges    # 0 la ID hoa don
${endpoint_hd_contains_customer_info}    /invoices?format=json&Includes=BranchName&Includes=Branch&Includes=InvoiceDeliveries&Includes=TableAndRoom&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&UsingStoreProcedure=false&%24inlinecount=allpages&%24top=100&ExpectedDeliveryFilterType=alltime
${endpoint_hd_contains_product_info}    /invoices/{0}/details?format=json&Includes=ProductName&Includes=ProductSName&Includes=ProductCode&Includes=SubTotal&Includes=Product&ForSale=true&%24inlinecount=allpages&%24top=100
${endpoint_kenhbanhang}    /salechannel?IncludeId=0&IsActive=true
${endpoint_hoadon}    /invoices?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=TableAndRoom&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&UsingStoreProcedure=false&%24inlinecount=allpages&%24top=100&ExpectedDeliveryFilterType=alltime&%24filter=(BranchId+eq+{0}+and+PurchaseDate+eq+%27year%27+and+(Status+eq+3+or+Status+eq+1+or+Status+eq+5+or+Status+eq+2))    # 0: branchid
${endpoint_hoadon_giaohang}    /invoices?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=TableAndRoom&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true
${endpoint_phieu_thanhtoan_hd}    /payments?InvoiceId={0}&format=json&Includes=User&Includes=CustomerName&Includes=Invoice&GroupCode=true&%24inlinecount=allpages&%24top=15    #id hóa đơn
${endpoint_hd_all_delivery_status}    /invoices?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=TableAndRoom&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&UsingStoreProcedure=false&%24inlinecount=allpages&ExpectedDeliveryFilterType=alltime&%24filter=(BranchId+eq+{0}+and+PurchaseDate+eq+%27year%27+and+(Status+eq+3+or+Status+eq+1+or+Status+eq+5+or+Status+eq+2))    #branch id
${enpoint_kenh_ban_hang}    /salechannel
${endpoint_warranty_detail_in_invoice}   /invoice-warranty/list-by-product?InvoiceId={0}&ProductId={1}
${endpoint_list_invoice_currentdate}    /invoices?format=json&%24filter=(BranchId+eq+{0}+and+(PurchaseDate+ge+datetime%27{1}T00%3A00%3A00%27)+and+(Status+eq+3+or+Status+eq+1))   #branch id - current date
${endpoint_summary_inv_currentdate}   /invoices/dashboard?$filter=(BranchId+eq+{0}+and+(Status+eq+1+or+Status+eq+3)+and+(PurchaseDate+ge+datetime%27{1}T00:00:00%27))   #branch id - current date
${endpoint_hoadon_nhathuoc}       /invoices?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&Includes=Returns&Includes=InvoiceMedicine&Includes=PriceBook&UsingTotalApi=true&UsingStoreProcedure=false&%24inlinecount=allpages&ExpectedDeliveryFilterType=alltime
${endpoint_shipping}    /v1/get-order?ORDER_NUMBER={0}&client_code={1}    #0 ma van don - 1 ma DTGH
${endpoint_invoice_omni}      /omnichannel/getChannelInvoiceSyncError?kvuniqueparam=2020
${endpoint_list_invoice}      /invoices/list?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&Includes=Returns&Includes=InvoiceMedicine&Includes=PriceBook&UsingTotalApi=true&UsingStoreProcedure=false
${endpoint_hd_sreach}    /Orders?format=json&Includes=Branch&Includes=Customer&Includes=Payments&Includes=Seller&Includes=User&Includes=InvoiceOrderSurcharges&Includes=DeliveryInfoes&Includes=DeliveryPackages&ForSummaryRow=true&ForManageScreen=true&Includes=SaleChannel&Includes=Invoices&Includes=OrderPromotions&Includes=InvoiceWarranties&%24inlinecount=allpages&CodeKey={}&DescriptionKey=&DescriptionProductKey=&ProductCodeKey=&ProductNameKey=&CustomerKey=&UserNameKey=&UserNameCreatedKey=&InvoiceCode=&DeliveryCode=&ExpectedDeliveryFilterType=alltime&ListStatus=%5B1%2C5%2C2%2C3%5D&%24top=15&%24filter=(BranchId+eq+${BRANCH_ID}+and+PurchaseDate+eq+%27month%27+and+PurchaseDate+eq+%27month%27)
*** Keywords ***
Kiểm tra thông tin hóa đơn sau khi tắt thông tin KH
    [Arguments]     ${ma_hd}     @{check_msg}
    ${res}     Lấy thông tin hóa đơn       ${ma_hd}
    should not contains     ${res.text}    @{check_msg}

Click Thanh toán với đối tác giao hàng cho hóa đơn shopee
    [Arguments]    ${ma_dh}     ${cod_price}=none    #mã hóa đơn không có HDSPE ví dụ: KOL1666003300884    cod_price = số tiền khách đã trả
    ${id_hd}    get invoice id      ${ma_dh}
    ${resp}    Lấy thông tin hóa đơn     ${ma_dh}
    ${DeliveryInfoId}    set variable     ${resp.json()['DeliveryInfo']['Id']}
    ${PartnerDeliveryId}    set variable     ${resp.json()['DeliveryInfo']['DeliveryBy']}
    ${Fee}    set variable     ${resp.json()['Debt']}
    ${Fee}     convert to integer    ${Fee}
    ${CodPrice_1}    set variable     ${resp.json()['DeliveryInfo']['OriginalCod']}
    ${cod_price}    set variable if     '${cod_price}'!='none'     ${cod_price}     ${CodPrice_1}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${body}    catenate     {"DeliveryPayments":[{"DeliveryInfoId":${DeliveryInfoId},"InvoiceId":${id_hd},"PartnerDeliveryId":${PartnerDeliveryId},"BranchId":${BRANCH_ID},"Fee":${Fee},"CodPrice":${cod_price},"Method":"Cash","AccountId":0}],"IsCompleteInvoice":true,"CheckType":0,"IgnoreRunBg":true}
    ${path}          catenate      /clientdelivery/makePaymentDeliveryFeeAndCOD
    log    ${path}
    Create Session    API    ${API_URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}    data=${body}
    log    ${response.text}
#    should contain      ${response.text}    Thanh toán thành công hóa đơn HDSPE_${ma_dh}
    should contain      ${response.text}    Thanh toán thành công hóa đơn
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Get Endpoint Invoice incl product info
    [Arguments]    ${id}
    [Timeout]    5 mins
    ${ep}    StringFormat.Format String    ${endpoint_hd_contains_product_info}    ${id}
    Return From Keyword    ${ep}

Get product exchange info
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${get_first_ma_hd}    Get data from API    ${endpoint_hoadon_giaohang}    $..Data[1].Code
    ${jsonpath_ten_kh}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].CustomerCode    ${get_first_ma_hd}
    ${get_ten_kh}    Get data from API    ${endpoint_hd_contains_customer_info}    ${jsonpath_ten_kh}
    ${ID}    Get data from API    ${endpoint_hd_contains_customer_info}    $..Data[1].Id
    ${endpoint_incl_product}    Get Endpoint Invoice incl product info    ${ID}
    ${get_ma_sp_tra}    Get data from API    ${endpoint_incl_product}    $..Product.Code
    Return From Keyword    ${get_first_ma_hd}    ${get_ten_kh}    ${get_ma_sp_tra}

Get invoice info
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    should not be equal as numbers    ${get_invoice_id}     0
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_thoigian_hd}    Get data from API    ${endpoint_invoice_by_id}    $.PurchaseDate
    ${get_ma_kh}    Get data from API    ${endpoint_invoice_by_id}    $.CustomerCode
    ${get_banggia_by_hd}    Get data from API    ${endpoint_invoice_by_id}    $..PriceBook.CompareName
    ${get_ma_dh_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $..OrderId
    ${get_trangthai}    Get data from API    ${endpoint_invoice_by_id}    $.StatusValue
    ${get_branch}    Get data from API    ${endpoint_invoice_by_id}    $.BranchId
    ${get_nguoi_ban_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.SoldBy.GivenName
    ${get_nguoi_tao_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.User.GivenName
    ${get_id_kenh_bh}    Get data from API    ${endpoint_kenhbanhang}    $..Data[0].Id
    ${endpoint_kenh_bh_by_id}    StringFormat.Format String    ${endpoint_kenhbanhang}    ${get_id_kenh_bh}
    ${get_ten_kenh_bh}    Get data from API    ${endpoint_kenhbanhang}    $..Data..Name
    Return From Keyword    ${get_thoigian_hd}    ${get_ma_kh}    ${get_banggia_by_hd}    ${get_ma_dh_in_hd}    ${get_trangthai}    ${get_branch}
    ...    ${get_nguoi_ban_in_hd}    ${get_nguoi_tao_in_hd}    ${get_ten_kenh_bh}

Get every single product sale in detail in invoice
    [Arguments]    ${invoice_code}    ${input_ma_sp}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${jsonpath_ten_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..FullName    ${input_ma_sp}
    ${jsonpath_soluong_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..Quantity    ${input_ma_sp}
    ${jsonpath_discount_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..Discount    ${input_ma_sp}
    ${jsonpath_giaban_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..Price    ${input_ma_sp}
    ${jsonpath_thanhtien_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..SubTotal    ${input_ma_sp}
    ${get_ten_sp_in_hd}    Get data from API    ${endpoint_invoice_by_id}    ${jsonpath_ten_hh}
    ${get_so_luong_in_hd}    Get data from API    ${endpoint_invoice_by_id}    ${jsonpath_soluong_hh}
    ${get_don_gia_in_hd}    Get data from API    ${endpoint_invoice_by_id}    ${jsonpath_giaban_hh}
    ${get_discount_sp}    Get data from API    ${endpoint_invoice_by_id}    ${jsonpath_discount_hh}
    ${get_thanhtien_by_product}    Get data from API    ${endpoint_invoice_by_id}    ${jsonpath_thanhtien_hh}
    Return From Keyword    ${get_ten_sp_in_hd}    ${get_so_luong_in_hd}    ${get_don_gia_in_hd}    ${get_discount_sp}    ${get_thanhtien_by_product}

Assert sale products info in invoice
    [Arguments]    ${item_productcode}    ${item_product_name_bf_ex}    ${item_num_bf_ex}    ${item_baseprice_bf_ex}    ${item_discount_product}    ${item_totalsale_by_product}
    ...    ${invoice_code}
    [Timeout]    5 mins
    ${get_ten_sp_in_hd}    ${get_so_luong_in_hd}    ${get_don_gia_in_hd}    ${get_discount_sp}    ${get_thanhtien_by_product}    Get every single product sale in detail in invoice    ${invoice_code}
    ...    ${item_productcode}
    Should Be Equal As Strings    ${item_product_name_bf_ex}    ${get_ten_sp_in_hd}
    Should Be Equal As Numbers    ${item_num_bf_ex}    ${get_so_luong_in_hd}
    Should Be Equal As Numbers    ${item_baseprice_bf_ex}    ${get_don_gia_in_hd}
    Should Be Equal As Numbers    ${item_discount_product}    ${get_discount_sp}
    Should Be Equal As Numbers    ${item_totalsale_by_product}    ${get_thanhtien_by_product}

Get invoice info payment
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_tong_so_luong}    Get data from API    ${endpoint_invoice_by_id}    $.TotalQuantity
    ${get_discount_hd}    Get data from API    ${endpoint_invoice_by_id}    $.Discount
    ${get_thu_khac}    Get data from API    ${endpoint_invoice_by_id}    $.Surcharge
    ${get_khach_can_tra}    Get data from API    ${endpoint_invoice_by_id}    $.Total
    ${get_khachtt}    Get data from API    ${endpoint_invoice_by_id}    $.TotalPayment
    Return From Keyword    ${get_tong_so_luong}    ${get_discount_hd}    ${get_thu_khac}    ${get_khach_can_tra}    ${get_khachtt}

Assert payment invoice
    [Arguments]    ${total_num}    ${dicount_invoice}    ${other_payment}    ${total}    ${total_payment}    ${invoice_code}
    [Timeout]    5 mins
    ${get_tong_so_luong}    ${get_discount_hd}    ${get_thu_khac}    ${get_khach_can_tra}    ${get_khachtt}    Get invoice info payment    ${invoice_code}
    Should Be Equal As Numbers    ${total_num}    ${get_tong_so_luong}
    Should Be Equal As Numbers    ${get_discount_hd}    ${dicount_invoice}
    Should Be Equal As Numbers    ${other_payment}    ${get_thu_khac}
    Should Be Equal As Numbers    ${get_khach_can_tra}    ${total}
    Should Be Equal As Numbers    ${total_payment}    ${get_khachtt}

Get invoice info incl khach can tra
    [Arguments]    ${input_mahang}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_danhmuc_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_search_product_key}    ${BRANCH_ID}    ${input_mahang}
    ${jsonpath_productid}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].ProductId    ${input_mahang}
    ${get_product_id}    Get data from API    ${endpoint_danhmuc_hh_co_dvt}    ${jsonpath_productid}
    ${endpoint_thekho_in_product}    StringFormat.Format String    ${endpoint_thekho}    ${get_product_id}    ${BRANCH_ID}
    ${get_first_ma_hd}    Get data from API    ${endpoint_thekho_in_product}    $.Data[0]..DocumentCode
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${get_first_ma_hd}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_ma_kh_by_hd}    Get data from API    ${endpoint_invoice_by_id}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..SubTotal
    ${get_khach_tt}    Get data from API    ${endpoint_invoice_by_id}    $.TotalPayment
    ${get_giamgia_hd}    Get data from API    ${endpoint_invoice_by_id}    $.Discount
    ${get_khachcantra}    Get data from API    ${endpoint_invoice_by_id}    $.Total
    ${get_trangthai}    Get data from API    ${endpoint_invoice_by_id}    $.StatusValue
    Return From Keyword    ${get_first_ma_hd}    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}
    ...    ${get_trangthai}

Get invoice info with new price
    [Arguments]    ${input_mahang}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${endpoint_danhmuc_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_search_product_key}    ${BRANCH_ID}    ${input_mahang}
    ${jsonpath_productid}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].ProductId    ${input_mahang}
    ${get_product_id}    Get data from API    ${endpoint_danhmuc_hh_co_dvt}    ${jsonpath_productid}
    ${endpoint_thekho_in_product}    StringFormat.Format String    ${endpoint_thekho}    ${get_product_id}    ${BRANCH_ID}
    ${get_first_ma_hd}    Get data from API    ${endpoint_thekho_in_product}    $.Data[0]..DocumentCode
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${get_first_ma_hd}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_discount_giamoi}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..Discount
    ${get_dongia_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..Price
    ${get_giamoi_in_hd}    Minus    ${get_dongia_in_hd}    ${get_discount_giamoi}
    ${get_ggsp}    Convert To String    ${get_discount_giamoi}
    ${get_ggsp}    Replace String    ${get_ggsp}    -    ${EMPTY}
    ${get_ggsp}    Convert To Number    ${get_ggsp}
    Return From Keyword    ${get_giamoi_in_hd}    ${get_ggsp}

Get serial number in invoice details
    [Arguments]    ${input_ma_hd}    ${input_mahang}
    [Timeout]    5 mins
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${input_ma_hd}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${jsonpathu_serialnumber}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')].SerialNumbers    ${input_mahang}
    ${get_list_serialnumber}    Get raw data from API    ${endpoint_invoice_by_id}    ${jsonpathu_serialnumber}
    Return From Keyword    ${get_list_serialnumber}

Get invoice details incl units
    [Arguments]    ${input_mahang}
    [Timeout]    5 mins
    ${endpoint_danhmuc_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_co_dvt}    ${BRANCH_ID}
    ${jsonpath_productid}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].ProductId    ${input_mahang}
    ${get_product_id}    Get data from API    ${endpoint_danhmuc_hh_co_dvt}    ${jsonpath_productid}
    ${endpoint_thekho_in_product}    StringFormat.Format String    ${endpoint_thekho}    ${get_product_id}    ${BRANCH_ID}
    ${get_first_ma_hd}    Get data from API    ${endpoint_thekho_in_product}    $.Data[0]..DocumentCode
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${get_first_ma_hd}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_ma_sp_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $..Product.Code
    ${get_tenhang_unit_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $..FullName
    ${get_so_luong_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..Quantity
    ${get_don_gia_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..Price
    ${get_discount_sp}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..Discount
    ${get_thanhtien_in_hd}    Get data from API    ${endpoint_invoice_by_id}    $.InvoiceDetails..SubTotal
    Return From Keyword    ${get_ma_sp_in_hd}    ${get_tenhang_unit_in_hd}    ${get_so_luong_in_hd}    ${get_don_gia_in_hd}    ${get_discount_sp}    ${get_thanhtien_in_hd}

Get delivery info frm invoice API
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${get_invoice_id}    Get invoice id    ${input_ma_hd}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}       Get Request and return body    ${endpoint_invoice_by_id}
    ${get_tennguoinhan_gh_in_hd}    Get data from response json       ${get_resp}    $.InvoiceDelivery.Receiver
    ${get_dienthoai_gh_in_hd}    Get data from response json     ${get_resp}    $.InvoiceDelivery.ContactNumber
    ${get_dia_chi_gh_in_hd}   Get data from response json    ${get_resp}    $.InvoiceDelivery.Address
    ${get_khuvuc_gh_in_hd}    Get data from response json     ${get_resp}    $.InvoiceDelivery.LocationName
    ${get_phuongxa_gh_in_hd}    Get data from response json     ${get_resp}    $.InvoiceDelivery.WardName
    ${get_nguoi_gh_in_hd}    Get data from response json     ${get_resp}    $..DeliveryDetail.PartnerCode
    ${get_ten_DTGH_in_hd}    Get data from response json     ${get_resp}    $..DeliveryDetail.PartnerName
    ${get_trongluong_gh_in_hd}    Get data from response json     ${get_resp}    $..InvoiceDelivery..Weight
    ${get_phi_gh_in_hd}    Get data from response json     ${get_resp}    $.InvoiceDelivery.Price
    ${get_trangthai_gh_in_hd}   Get data from response json     ${get_resp}    $..DeliveryDetail.Status
    ${get_trangthai_thuhotien}   Get data from response json     ${get_resp}    $..DeliveryDetail.UsingPriceCod
    Return From Keyword    ${get_tennguoinhan_gh_in_hd}    ${get_dienthoai_gh_in_hd}    ${get_dia_chi_gh_in_hd}    ${get_khuvuc_gh_in_hd}    ${get_phuongxa_gh_in_hd}    ${get_nguoi_gh_in_hd}
    ...    ${get_ten_DTGH_in_hd}      ${get_trongluong_gh_in_hd}    ${get_phi_gh_in_hd}     ${get_trangthai_gh_in_hd}   ${get_trangthai_thuhotien}

Get invoice code and total payment frm API
    [Arguments]    ${input_ma_kh}
    [Timeout]    5 mins
    ${jsonpath_id_khachhang}    StringFormat.Format String    $.Data[?(@.Code == '{0}')].Id    ${input_ma_kh}
    ${get_id_khachhang}    Get data from API    ${endpoint_khachhang}    ${jsonpath_id_khachhang}
    ${endpoint_lichsu_bantrahang}    StringFormat.Format String    ${endpoint_tab_lichsu_bantrahang}    ${get_id_khachhang}
    ${get_ma_hd}    Get data from API    ${endpoint_lichsu_bantrahang}    $.Data[0]..Code
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $.Data[?(@.Code == '{0}')].Id    ${get_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_hd_detail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_khachthanhtoan_in_hd}    Get data from API    ${endpoint_hd_detail}    $.TotalPayment
    Return From Keyword    ${get_ma_hd}    ${get_khachthanhtoan_in_hd}

Get PTT invoice info
    [Arguments]    ${input_ma_hd}
    [Documentation]    1. Chọn hóa đơn 2.Click Tab lịch sử thanh toán 3. Get phiếu thanh toán hóa đơn
    [Timeout]    5 mins
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code =="{0}")].Id    ${input_ma_hd}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_phieu_tt_hd}    StringFormat.Format String    ${endpoint_phieu_thanhtoan_hd}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_phieu_tt_hd}
    ${get_ma_phieu_tt}    Get data from response json    ${get_resp}    $..Code
    ${get_phuongthuc_tt}    Get data from response json    ${get_resp}    $..Method
    ${get_trangthai_tt}    Get data from response json    ${get_resp}    $..Status
    ${get_tienthu_tt}    Get data from response json    ${get_resp}    $..Amount
    Return From Keyword    ${get_ma_phieu_tt}    ${get_phuongthuc_tt}    ${get_trangthai_tt}    ${get_tienthu_tt}

Create invoice with delivery
    [Arguments]    ${input_ma_kh}    ${input_ma_hang}    ${input_soluong}    ${input_trangthai_gh}    ${input_ma_dtgh}    ${phi_gh}
    ...    ${input_ngay_gh}    ${input_khtt}
    [Timeout]    5 mins
    Add new invoice no payment frm API    ${input_ma_kh}    ${input_ma_hang}    ${input_soluong}    ${input_trangthai_gh}    ${input_ma_dtgh}    ${phi_gh}
    ...    ${input_ngay_gh}    ${input_khtt}

Get list product frm Invoice API
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_hd }    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_invoicedetail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd }
    ${get_list_hh_in_order}    Get raw data from API    ${endpoint_invoicedetail}    $.InvoiceDetails..Code
    Return From Keyword    ${get_list_hh_in_order}

Get invoice info by invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $..CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $..Total
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_trangthai}

Get invoice info incase discount by invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    Log    ${endpoint_hoadon_by_branch}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.Total
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}

Assert values of Invoice
     [Arguments]     ${invoice_code}       ${input_invoice_discount}      ${result_tongtienhang}     ${result_khachcantra}      ${actual_khachtt}       ${input_bh_ma_kh}       ${result_discount_invoice}
     ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}    Get invoice info incase discount by invoice code    ${invoice_code}
     Run Keyword If    ${input_invoice_discount} == 0    Should Be Equal As Numbers    ${get_khachcantra}    ${result_tongtienhang}     ELSE    Should Be Equal As Numbers    ${get_tong_tien_hang}    ${result_tongtienhang}
     Run Keyword If    ${input_invoice_discount} == 0    Log    Ignore validate    ELSE    Should Be Equal As Numbers    ${get_tong_tien_hang}    ${result_tongtienhang}
     Should Be Equal As Numbers    ${get_khachcantra}    ${result_khachcantra}
     Should Be Equal As Numbers    ${get_khach_tt}    ${actual_khachtt}
     Should Be Equal As Strings    ${get_ma_kh_by_hd}    ${input_bh_ma_kh}
     Should Be Equal As Numbers    ${get_giamgia_hd}    ${result_discount_invoice}
     Should Be Equal As Strings    ${get_trangthai}    Hoàn thành

Assert Invoice until success
     [Arguments]     ${invoice_code}       ${input_invoice_discount}      ${result_tongtienhang}     ${result_khachcantra}      ${actual_khachtt}       ${input_bh_ma_kh}       ${result_discount_invoice}
     Wait Until Keyword Succeeds    5 times     3 s    Assert values of Invoice    ${invoice_code}       ${input_invoice_discount}      ${result_tongtienhang}     ${result_khachcantra}      ${actual_khachtt}       ${input_bh_ma_kh}       ${result_discount_invoice}

Get invoice info have note by invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_resp_hd}    Get Request and return body    ${endpoint_hoadon_by_branch}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${jsonpath_ghichu}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Description    ${invoice_code}
    ${get_invoice_id}    Get data from response json    ${get_resp_hd}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $..CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $..Total
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_khach_tt}    Convert To Number    ${get_khach_tt}    0
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    ${get_ghichu}    Get data from response json    ${get_resp_hd}    ${jsonpath_ghichu}
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_trangthai}    ${get_ghichu}

Get invoice info have note incase discount by invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_resp_hd}    Get Request and return body    ${endpoint_hoadon_by_branch}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${jsonpath_ghichu}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Description    ${invoice_code}
    ${get_invoice_id}    Get data from response json    ${get_resp_hd}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_khach_tt}    Convert To Number    ${get_khach_tt}    0
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.Total
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    ${get_ghichu}    Get data from response json    ${get_resp_hd}    ${jsonpath_ghichu}
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}
    ...    ${get_ghichu}

Get invoice info after allocate
    [Arguments]    ${invoice_code}    ${input_phieuthanhtoan}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_khach_tt}    Get data from API    ${endpoint_invoice_by_id}    $.TotalPayment
    ${endpoint_ptt_by_id}   StringFormat.Format String    ${endpoint_phieu_thanhtoan_hd}    ${get_invoice_id}
    ${jsonpath_ptt_pb}    StringFormat.Format String    $..Data[?(@.Code == "{0}")].PaidValue    ${input_phieuthanhtoan}
    ${get_ptt_pb}   Get data from API    ${endpoint_ptt_by_id}    ${jsonpath_ptt_pb}
    Return From Keyword    ${get_khach_tt}    ${get_ptt_pb}

Get invoice info with other branch and user
    [Arguments]    ${invoice_code}    ${input_ten_branch}   ${input_ten_user}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${get_branch_id}    Get BranchID by BranchName    ${input_ten_branch}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${get_branch_id}
    ${get_resp_hd}    Get Request and return body from API by BranchID and UserID    ${get_branch_id}    ${endpoint_hoadon_by_branch}    ${input_ten_user}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from response json    ${get_resp_hd}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body from API by BranchID and UserID    ${get_branch_id}    ${endpoint_invoice_by_id}    ${input_ten_user}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_khach_tt}    Convert To Number    ${get_khach_tt}    0
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.Total
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}

Get list quantity and gia tri quy doi by invoice code
    [Arguments]    ${list_product}    ${input_ma_hd}
    [Timeout]    5 mins
    ${list_soluong_in_hd}    Create List
    ${list_giatri_quydoi_in_hd}    Create List
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${input_ma_hd}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    FOR    ${input_ma_hang}    IN    @{list_product}
        ${jsonpath_soluong}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}' )].Quantity    ${input_ma_hang}
        ${jsonpath_giatri_quydoi}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}' )]..ConversionValue    ${input_ma_hang}
        ${get_so_luong_in_hd}    Get data from response json    ${get_resp}    ${jsonpath_soluong}
        ${get_giatri_quydoi_in_hd}    Get data from response json    ${get_resp}    ${jsonpath_giatri_quydoi}
        Append To List    ${list_soluong_in_hd}    ${get_so_luong_in_hd}
        Append To List    ${list_giatri_quydoi_in_hd}    ${get_giatri_quydoi_in_hd}
    END
    Return From Keyword    ${list_soluong_in_hd}    ${list_giatri_quydoi_in_hd}

Delete invoice by invoice code
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${invoice_code}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_delete_hd}    StringFormat.Format String    ${endpoint_delete_hd}    ${get_id_hd}    ${invoice_code}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/x-www-form-urlencoded
    ${resp}=    RequestsLibrary.Delete Request    lolo    ${endpoint_delete_hd}    headers=${headers}    allow_redirects=True
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Delete list invoice by list code
    [Arguments]    ${order_code}
    [Timeout]    5 mins
    ${get_list_invoice_code}    Get list invoice code frm Order api    ${order_code}
    FOR    ${item_code}    IN    @{get_list_invoice_code}
        Delete invoice by invoice code    ${item_code}
    END


Delete invoice by invoice code and other branch
    [Arguments]    ${invoice_code}    ${inpute_ten_branch}
    [Timeout]    5 mins
    ${get_branch_id}    Get BranchID by BranchName    ${inpute_ten_branch}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${invoice_code}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${get_branch_id}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_delete_hd}    StringFormat.Format String    ${endpoint_delete_hd}    ${get_id_hd}    ${invoice_code}
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/x-www-form-urlencoded
    ${resp}=    RequestsLibrary.Delete Request    lolo    ${endpoint_delete_hd}    headers=${headers}    allow_redirects=True
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get list product after create invoice
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${get_id_hd }    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoice_detail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd }
    ${get_resp}    Get Request and return body    ${endpoint_invoice_detail}
    ${get_list_hh_in_hd}    Get raw data from response json    ${get_resp}    $.InvoiceDetails..Code
    Return From Keyword    ${get_list_hh_in_hd}

Get status and customer payment to invoice
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${input_ma_hd}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_trangthai_hd}    Get data from response json    ${get_resp}    $.Status
    ${get_khach_can_tra}    Get data from response json    ${get_resp}    $.Total
    Return From Keyword    ${get_trangthai_hd}    ${get_khach_can_tra}

Assert delivery info not time in invoice
    [Arguments]    ${input_ma_hd}    ${get_ten_kh_bf_execute}    ${get_dienthoai_kh_bf_execute}    ${get_diachi_kh_bf_execute}    ${get_khuvuc_kh_bf_execute}    ${get_phuongxa_kh_bf_execute}
    ...    ${input_ma_dtgh}    ${result_trongluong_gh}    ${input_phi_gh}
    [Timeout]    5 mins
    ${get_tennguoinhan_gh_af_execute}    ${get_dienthoai_gh_af_execute}    ${get_dia_chi_gh_af_execute}    ${get_khuvuc_gh_af_execute}    ${get_phuongxa_gh_af_execute}    ${get_nguoi_gh_af_execute}    ${get_ten_DTGH_af_execute}
    ...    ${get_trongluong_gh_af_execute}    ${get_phi_gh_af_execute}      ${get_trangthai_gh_af_execute}  ${get_trangthai_thuhotien}   Get delivery info frm invoice API
    ...    ${input_ma_hd}
    ${get_trangthai_hd}    ${get_khach_can_tra}    Get status and customer payment to invoice    ${input_ma_hd}
    Should Be Equal As Strings    ${get_tennguoinhan_gh_af_execute}    ${get_ten_kh_bf_execute}
    Should Be Equal As Numbers    ${get_dienthoai_gh_af_execute}    ${get_dienthoai_kh_bf_execute}
    Should Be Equal As Strings    ${get_dia_chi_gh_af_execute}    ${get_diachi_kh_bf_execute}
    Should Be Equal As Strings    ${get_khuvuc_gh_af_execute}    ${get_khuvuc_kh_bf_execute}
    Should Be Equal As Strings    ${get_phuongxa_gh_af_execute}    ${get_phuongxa_kh_bf_execute}
    Should Be Equal As Strings    ${get_nguoi_gh_af_execute}    ${input_ma_dtgh}
    Should Be Equal As Numbers    ${get_trongluong_gh_af_execute}    ${result_trongluong_gh}
    Should Be Equal As Numbers    ${get_phi_gh_af_execute}    ${input_phi_gh}
    Run Keyword If    '${get_trangthai_gh_af_execute}' == '1' or '${get_trangthai_gh_af_execute}' == '2'    Should Be Equal As Numbers    ${get_trangthai_hd}    3

Get delivery status frm Invoice
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${get_invoice_id}    Get invoice id    ${input_ma_hd}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp_hd}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_trangthai_gh_in_hd}    Get data from response json    ${get_resp_hd}    $.InvoiceDelivery..Status
    ${get_khach_can_tra}    Get data from response json    ${get_resp_hd}    $.Total
    Return From Keyword    ${get_trangthai_gh_in_hd}    ${get_khach_can_tra}

Get delivery info frm shipping api
    [Arguments]    ${input_mavandon}    ${input_ma_dtgh}
    ${endpoint_shipping}    StringFormat.Format String    ${input_mavandon}    ${input_ma_dtgh}
    ${get_resp_shipping}    Post Request and return body frm shipping api    ${endpoint_shipping}
    ${get_money_total}    Get data from response json    ${get_resp_shipping}    $..MONEY_TOTAL
    ${get_status}    Get data from response json    ${get_resp_shipping}    $..ORDER_STATUS
    ${get_tienthuho}    Get data from response json    ${get_resp_shipping}    $..MONEY_COLLECTION


Get invoice info by delivery invoice code
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon_giaohang}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_tong_tien_hang}    Get data from API    ${endpoint_invoice_by_id}    $..Total
    ${get_khach_tt}    Get data from API    ${endpoint_invoice_by_id}    $..PayingAmount
    Return From Keyword    ${get_tong_tien_hang}    ${get_khach_tt}

Get invoice info incase discount by delivery invoice code
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_giamgia_hd}    Replace floating point    ${get_giamgia_hd}
    ${get_khachcantra}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_invoice_by_id}    $.Total
    Return From Keyword    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}

Get invoice info incase discount and haved payment by invoice code
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $..TotalPayment
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.Total
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}

Get PTT to invoice have deposit refund
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${input_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_phieu_tt_hd}    StringFormat.Format String    ${endpoint_phieu_thanhtoan_hd}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_phieu_tt_hd}
    ${get_ma_phieu_tt}    Get data from response json    ${get_resp}    $..Code
    ${get_phuongthuc_tt}    Get data from response json    ${get_resp}    $..Method
    ${get_trangthai_tt}    Get data from response json    ${get_resp}    $..Status
    ${get_tienthu_tt_before}    Get data from response json    ${get_resp}    $..Amount
    ${get_tienthu_tt_before}    Convert To String    ${get_tienthu_tt_before}
    ${string_tienthu_tt}    Replace String    ${get_tienthu_tt_before}    -    ${EMPTY}
    ${get_tienthu_tt}    Convert To Number    ${string_tienthu_tt}
    Return From Keyword    ${get_ma_phieu_tt}    ${get_phuongthuc_tt}    ${get_trangthai_tt}    ${get_tienthu_tt}

Get list price after change pricebook frm invoice API
    [Arguments]    ${list_product}    ${input_ma_hd}
    [Timeout]    5 mins
    ${list_giaban}    Create List
    ${endpoint_danhmuc_hh_co_dvt}    StringFormat.Format String    ${endpoint_danhmuc_hh_co_dvt}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoice}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_invoice}
    FOR    ${input_ma_hh}    IN    @{list_product}
        ${jsonpath_id_hh}    StringFormat.Format String    $..InvoiceDetails[?(@.Product.Code == '{0}')].ProductId    ${input_ma_hh}
        ${get_id_hh}    Get data from response json    ${get_resp}    ${jsonpath_id_hh}
        ${jsonpath_giaban}    StringFormat.Format String    $.InvoiceDetails[?(@.ProductId == {0})].Price    ${get_id_hh}
        ${get_giaban}    Get data from response json    ${get_resp}    ${jsonpath_giaban}
        Append To List    ${list_giaban}    ${get_giaban}
    END
    Return From Keyword    ${list_giaban}

Get list product and quantity frm invoice API
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoicedetail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_invoicedetail}
    ${get_list_hh_in_hd}    Get raw data from response json    ${get_resp}    $.InvoiceDetails..Code
    ${get_list_sl_in_hd}    Get raw data from response json    ${get_resp}    $.InvoiceDetails..Quantity
    Return From Keyword    ${get_list_hh_in_hd}    ${get_list_sl_in_hd}

Get list discount and quantity frm invoice api
    [Arguments]    ${input_ma_hd}    ${list_product}
    [Timeout]    5 mins
    ${list_ggsp}    Create List
    ${list_quantity_in_hd}    Create List
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoicedetail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_invoicedetail}
    FOR    ${input_ma_hh}    IN    @{list_product}
        ${jsonpath_ggsp}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].Discount    ${input_ma_hh}
        ${jsonpath_ggsp_%}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].DiscountRatio    ${input_ma_hh}
        ${jsonpath_quantity_hh}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].Quantity    ${input_ma_hh}
        ${get_ggsp}    Get data from response json    ${get_resp}    ${jsonpath_ggsp}
        ${get_ggsp_%}    Get data from response json    ${get_resp}    ${jsonpath_ggsp_%}
        ${get_ggsp}    Set Variable If    0 < ${get_ggsp_%} < 100    ${get_ggsp_%}    ${get_ggsp}
        ${get_quantity}    Get data from response json    ${get_resp}    ${jsonpath_quantity_hh}
        Append To List    ${list_ggsp}    ${get_ggsp}
        Append To List    ${list_quantity_in_hd}    ${get_quantity}
    END
    Return From Keyword    ${list_ggsp}    ${list_quantity_in_hd}

Get list discount by product code
    [Arguments]    ${input_ma_hd}    ${list_product}
    [Timeout]    5 mins
    ${list_ggsp}    Create List
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoicedetail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_invoicedetail}
    FOR    ${input_ma_hh}    IN    @{list_product}
        ${jsonpath_ggsp}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].Discount    ${input_ma_hh}
        ${jsonpath_ggsp_%}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].DiscountRatio    ${input_ma_hh}
        ${get_ggsp}    Get data from response json    ${get_resp}    ${jsonpath_ggsp}
        ${get_ggsp_%}    Get data from response json    ${get_resp}    ${jsonpath_ggsp_%}
        ${get_ggsp}    Set Variable If    0 < ${get_ggsp_%} < 100    ${get_ggsp_%}    ${get_ggsp}
        Append To List    ${list_ggsp}    ${get_ggsp}
    END
    Return From Keyword    ${list_ggsp}

Get list newprice by product code
    [Arguments]    ${input_ma_hd}    ${input_ma_hh}    ${list_newprice}
    [Timeout]    5 mins
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_hd}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon}    ${jsonpath_id_hd}
    ${endpoint_invoicedetail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_invoicedetail}
    ${jsonpath_newprice}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].Price    ${input_ma_hh}
    ${jsonpath_discount}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code =='{0}')].Discount    ${input_ma_hh}
    ${get_newprice}    Get data from response json    ${get_resp}    ${jsonpath_newprice}
    ${get_discount}    Get data from response json    ${get_resp}    ${jsonpath_discount}
    ${result_giamoi}    Minus and round 2    ${get_newprice}    ${get_discount}
    Append To List    ${list_newprice}    ${result_giamoi}
    Return From Keyword    ${list_newprice}

Get additional invoice info by additional invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $..Total
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.NewInvoiceTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khachcantra}    ${get_khach_tt}    ${get_trangthai}

Get additional invoice info incase discount by additional invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Thông tin của hóa đơn đầu tiên:
    ...    Mã hóa đơn_top
    ...    Tên Khách hàng
    ...    Mã sản phẩm trả
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_ma_kh_by_hd}    Get data from response json    ${get_resp}    $.CustomerCode
    ${get_tong_tien_hang}    Get data from response json    ${get_resp}    $.SubTotal
    ${get_khach_tt}    Get data from response json    ${get_resp}    $.TotalPayment
    ${get_giamgia_hd}    Get data from response json    ${get_resp}    $.Discount
    ${get_khachcantra}    Get data from response json    ${get_resp}    $.NewInvoiceTotal
    ${get_trangthai}    Get data from response json    ${get_resp}    $.StatusValue
    Return From Keyword    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}

Get list quantity and gia tri quy doi frm additional invoice code
    [Arguments]    ${list_product}    ${input_ma_dth}
    [Timeout]    5 mins
    ${list_soluong_in_hd}    Create List
    ${list_giatriquydoi_in_hd}    Create List
    ${jsonpath_id_dth}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_ma_dth}
    ${endpoint_hd}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_dth }    Get data from API    ${endpoint_hd}    ${jsonpath_id_dth}
    ${endpoint_hoadon_detail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_dth }
    ${get_resp}    Get Request and return body    ${endpoint_hoadon_detail}
    FOR    ${item_ma_hang}    IN    @{list_product}
        ${jsonpath_soluong}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')].Quantity    ${item_ma_hang}
        ${jsonpath_giatri_quydoi}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')]..ConversionValue    ${item_ma_hang}
        ${get_so_luong_in_hd}    Get data from response json    ${get_resp}    ${jsonpath_soluong}
        ${get_giatri_quydoi_in_hd}    Get data from response json    ${get_resp}    ${jsonpath_giatri_quydoi}
        Append To list    ${list_soluong_in_hd}    ${get_so_luong_in_hd}
        Append To list    ${list_giatriquydoi_in_hd}    ${get_giatri_quydoi_in_hd}
    END
    Return From Keyword    ${list_soluong_in_hd}    ${list_giatriquydoi_in_hd}

Get Hoá đơn id theo mã đơn hàng
    [Arguments]    ${invoice_code}    # ex: KOL1649310648905
    ${BRANCH_ID}    catenate    ${BRANCH_ID}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8    Retailer=${RETAILER_NAME}
    create session      alias1    ${API_URL}   timeout=${timeout}     max_retries=${max_retries}
    ${endpoint_hd_sreach}    replace string using regexp    ${endpoint_hd_sreach}    {}    ${invoice_code}
    ${resp1}    get request    alias1    ${endpoint_hd_sreach}     headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    ${invoice_id}    get value from json      ${resp1.json()}    $..Data..Invoices..Id
    ${invoice_id}    set variable if    ${invoice_id}    ${invoice_id}[0]    0
    run keyword if    '${invoice_id}'=='0'    Mã hoá dơn "${invoice_code}" chưa được tạo
    [Return]      ${invoice_id}

Get invoice id
    [Arguments]    ${invoice_code}
    log    ${invoice_code}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}          catenate      /invoices/list?format=json&Includes=BranchName&Includes=Branch&Includes=DeliveryInfoes&Includes=DeliveryPackages&Includes=Customer&Includes=Payments&Includes=SoldBy&Includes=User&Includes=InvoiceOrderSurcharges&Includes=Order&ForSummaryRow=true&Includes=SaleChannel&Includes=Returns&Includes=InvoiceMedicine&Includes=PriceBook&UsingTotalApi=true&UsingStoreProcedure=false&%24inlinecount=allpages&CustomerKey=&UserNameKey=&CreateUserName=&SerialKey=&BatchExpireKey=&DescriptionProductKey=&DeliveryCode=&ExpectedDeliveryFilterType=alltime&OrderCode=&FiltersForOrm=%7B%22Code%22%3A%22{}%22%2C%22Description%22%3A%22%22%2C%22DescriptionProduct%22%3A%22%22%2C%22BranchIds%22%3A%5B${BRANCH_ID}%5D%2C%22PriceBookIds%22%3A%5B%5D%2C%22FromDate%22%3Anull%2C%22ToDate%22%3Anull%2C%22TimeRange%22%3A%22month%22%2C%22InvoiceStatus%22%3A%5B%223%22%2C%221%22%2C%225%22%2C%222%22%5D%2C%22UsingCod%22%3A%5B%5D%2C%22TableIds%22%3A%5B%5D%2C%22SalechannelIds%22%3A%5B%5D%2C%22StartDeliveryDate%22%3Anull%2C%22EndDeliveryDate%22%3Anull%2C%22UsingPrescription%22%3A2%2C%22Prescription%22%3A%22%22%2C%22Patient%22%3A%22%22%2C%22Diagnosis%22%3A%22%22%7D&%24top=15&%24filter=(substringof(%27{}%27%2CCode)+and+PurchaseDate+eq+%27month%27+and+(Status+eq+3+or+Status+eq+1+or+Status+eq+5+or+Status+eq+2))
    ${path}    replace string using regexp        ${path}     {}     ${invoice_code}
    log    ${path}
    Create Session    API    ${API_URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    log    ${response.json()['Data'][1]['Id']}
    ${get_id_invoice}    set variable if     ${response.json()['Data'][1]['Id']}     ${response.json()['Data'][1]['Id']}        0
    run keyword if      '${get_id_invoice}'=='0'    FAIL     mã hóa đơn ${input_ma_dh} chưa tạo thành công
    [Return]      ${get_id_invoice}

Lấy thông tin hóa đơn
    [Arguments]     ${ma_hd}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${id_hd}    Get invoice id     ${ma_hd}
    ${path}          catenate      /invoices/${id_hd}?Includes=TotalQuantity%2COrder%2CUser%2CSoldBy%2CReturn%2CPayments%2CCustomer%2CPriceBook%2CInvoicePromotions%2CInvoiceOrderSurcharges%2CInvoiceWarranties%2CDeliveryPayments
    log    ${path}
    Create Session    API    ${API_URL}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Get Request    API    ${path}
    log    ${response.text}
    ${purchase_date}      get value from json      ${response.json()}       $.PurchaseDate
    [Return]     ${response}

Kiểm tra trạng thái giao trong thông tin giao hàng
    [Documentation]        Key: 1, Value: "Chờ xử lý"                           Key: 6, Value: "Đã hủy"
                    ...    Key: 7, Value: "Đang lấy hàng",                      Key: 3, Value: "Giao thành công"
                    ...    Key: 8, Value: "Chờ lấy lại"                         Key: 11, Value: "Chờ chuyển hoàn"
                    ...    Key: 9, Value: "Đã lấy hàng"                         Key: 4, Value: "Đang chuyển hoàn"
                    ...    Key: 2, Value: "Đang giao hàng"                      Key: 12, Value: "Chờ chuyển hoàn lại"
                    ...    Key: 10, Value: "Chờ giao lại"                       Key: 5, Value: "Đã chuyển hoàn"
    [Arguments]     ${ma_dh}     ${expect_key}     @{check_msg}
    ${res}    Lấy thông tin hóa đơn    ${ma_dh}
    ${res1}    catenate     ${res.json()['DeliveryInfo']}
    LOG    ${res1}
    ${status}   catenate    ${res.json()['DeliveryInfo']['Status']}
    log      ${status}
    should be equal as strings    ${status}[0]     ${expect_key}
    should contains     ${res1}     @{check_msg}

Get invoice detail id
    [Arguments]    ${invoice_code}
    ${get_invoice_id}    Get invoice id    ${invoice_code}
    ${endpoint_chi_tiet_hd}    StringFormat.Format String    ${endpoint_hd_contains_product_info}    ${get_invoice_id}
    ${jsonpath_invoice_detail_id}    StringFormat.Format String    $..Data[?(@.InvoiceId== {0})].Id    ${get_invoice_id}
    ${get_invoice_detail_id}    Get data from API    ${endpoint_chi_tiet_hd}    ${jsonpath_invoice_detail_id}
    Return From Keyword    ${get_invoice_detail_id}

Get list invoicedetail id frm invoice api
    [Arguments]    ${invoice_code}    ${list_product}
    [Timeout]    3 minutes
    ${get_invoice_id}    Get invoice id    ${invoice_code}
    ${endpoint_chi_tiet_hd}    StringFormat.Format String    ${endpoint_hd_contains_product_info}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_chi_tiet_hd}
    ${list_invoice_detail_id}    Create List
    FOR    ${item_product}    IN    @{list_product}
        ${jsonpath_id_orderdetail}    StringFormat.Format String    $.InvoiceDetails[?(@.Product.Code == '{0}')].Id    ${item_product}
        ${get_id_invoicedetail}    Get data from response json    ${get_resp}    ${jsonpath_id_orderdetail}
        Append to list    ${list_invoice_detail_id}    ${get_id_invoicedetail}
    END
    Return From Keyword    ${list_invoice_detail_id}

Get list imei by product code in invoice
    [Arguments]    ${ma_hd}    ${list_product}
    ${get_invoice_id}    Get invoice id    ${ma_hd}
    ${endpoint_chitiet_hd}    StringFormat.Format String    ${endpoint_hd_contains_product_info}    ${get_invoice_id}
    ${resp}    Get Request and return body    ${endpoint_chitiet_hd}
    ${get_list_pr_id}    Get list product id thr API    ${list_product}
    ${list_imei}    Create List
    FOR    ${item_pr}    IN ZIP    ${get_list_pr_id}
        ${jsonpath_serail}    StringFormat.Format String    $.Data[?(@.ProductId=={0})].SerialNumbers    ${item_pr}
        ${get_serial}    Get raw data from response json    ${resp}    ${jsonpath_serail}
        Append To List    ${list_imei}    ${get_serial}
    END
    Log    ${list_imei}
    Return From Keyword    ${list_imei}

Get sale channel id thr API
    [Arguments]    ${ten_kenh}
    ${jsonpath_id_kenh}    StringFormat.Format String    $..Data[?(@.Name == '{0}')].Id    ${ten_kenh}
    ${get_id_kenh}    Get data from API    ${endpoint_kenhbanhang}    ${jsonpath_id_kenh}
    Return From Keyword    ${get_id_kenh}

Create json for Invoice Details
     [Arguments]         ${list_product_id}       ${list_product_type}      ${get_list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}
     ${liststring_prs_invoice_detail}     Set Variable      needdel
     FOR    ${item_product_id}      ${item_product_type}       ${item_price}       ${item_num}        ${item_discount_value}       ${item_result_discountproduct}        ${item_discount_type}      ${item_imei}       IN ZIP       ${list_product_id}       ${list_product_type}      ${get_list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}
         ${item_result_discountproduct}=        Run Keyword If     '${item_discount_type}' == 'none'    Set Variable      null       ELSE IF     '${item_discount_type}' == 'changedown'      Minus     0       ${item_result_discountproduct}     ELSE     Set Variable    ${item_result_discountproduct}
         ${item_discount_ratio}=       Run Keyword If    '${item_discount_type}' == 'dis'     Set Variable       ${item_discount_value}        ELSE      Set Variable      null
         ${item_imei}=      Run Keyword If    '${item_product_type}' == 'imei'       Set Variable    ${item_imei}      ELSE      Set Variable     ${EMPTY}
         ${item_imei_string}       Convert List to String    ${item_imei}
         ${payload_each_product}        StringFormat.Format String       {{"BasePrice":150000,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","Price":{1},"ProductId":{0},"Quantity":{2},"ProductCode":"Combo30","SerialNumbers":"{5}","Discount":{3},"DiscountRatio":{4},"ProductName":"Set nước hoa Vial 06","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null,"ProductBatchExpireId":null,"CategoryId":795902,"Unit":"","Uuid":"","ProductWarranty":[]}}       ${item_product_id}      ${item_price}       ${item_num}       ${item_result_discountproduct}         ${item_discount_ratio}        ${item_imei_string}
         Log        ${payload_each_product}
         ${liststring_prs_invoice_detail}       Catenate      SEPARATOR=,      ${liststring_prs_invoice_detail}      ${payload_each_product}
     END
     ${liststring_prs_invoice_detail}       Replace String      ${liststring_prs_invoice_detail}       needdel,       ${EMPTY}      count=1
     Log       ${liststring_prs_invoice_detail}
     Return From Keyword      ${liststring_prs_invoice_detail}

Create json in case promotion for Invoice Details
    [Arguments]         ${list_product_id}       ${list_product_type}      ${get_list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}      ${list_promotion_id}
    ${liststring_prs_invoice_detail}     Set Variable      needdel
    FOR    ${item_product_id}      ${item_product_type}       ${item_price}       ${item_num}        ${item_discount_value}       ${item_result_discountproduct}        ${item_discount_type}      ${item_imei}       ${item_promotion_id}     IN ZIP       ${list_product_id}       ${list_product_type}      ${get_list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}        ${list_promotion_id}
        ${item_result_discountproduct}=        Run Keyword If     '${item_discount_type}' == 'none'    Set Variable      null       ELSE IF     '${item_discount_type}' == 'changedown'      Minus     0       ${item_result_discountproduct}     ELSE     Set Variable    ${item_result_discountproduct}
        ${item_discount_ratio}=       Run Keyword If    '${item_discount_type}' == 'dis'     Set Variable       ${item_discount_value}        ELSE      Set Variable      null
        ${item_imei}=      Run Keyword If    '${item_product_type}' == 'imei'       Set Variable    ${item_imei}      ELSE      Set Variable     ${EMPTY}
        ${item_imei_string}       Convert List to String    ${item_imei}
        ${payload_each_product}        StringFormat.Format String       {{"BasePrice":150000,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","Price":{1},"ProductId":{0},"Quantity":{2},"ProductCode":"Combo30","SerialNumbers":"{5}","Discount":{3},"DiscountRatio":{4},"ProductName":"Set nước hoa Vial 06","SalePromotionId":{6},"PriceByPromotion":null,"PromotionParentProductId":null,"ProductBatchExpireId":null,"CategoryId":795902,"Unit":"","Uuid":"","ProductWarranty":[]}}       ${item_product_id}      ${item_price}       ${item_num}       ${item_result_discountproduct}         ${item_discount_ratio}        ${item_imei_string}      ${item_promotion_id}
        Log        ${payload_each_product}
        ${liststring_prs_invoice_detail}       Catenate      SEPARATOR=,      ${liststring_prs_invoice_detail}      ${payload_each_product}
    END
    ${liststring_prs_invoice_detail}       Replace String      ${liststring_prs_invoice_detail}       needdel,       ${EMPTY}      count=1
    Log       ${liststring_prs_invoice_detail}
    Return From Keyword      ${liststring_prs_invoice_detail}

Create json for Invoice Details in case multi-lines
      [Arguments]         ${list_product_id}       ${list_product_type}      ${list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}
      ${liststring_prs_invoice_detail}     Set Variable      needdel
      FOR    ${item_product_id}      ${item_product_type}       ${item_price}       ${item_list_num}        ${item_list_discount_value}       ${item_list_result_discountproduct}        ${item_list_discount_type}      ${item_list_imei}       IN ZIP       ${list_product_id}       ${list_product_type}      ${list_baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei_all}
          ${liststring_eachproduct_incl_mullines}       Create json for each product in Invoice Details in case multi-lines     ${item_product_id}      ${item_product_type}       ${item_price}       ${item_list_num}        ${item_list_discount_value}       ${item_list_result_discountproduct}        ${item_list_discount_type}      ${item_list_imei}
          ${liststring_prs_invoice_detail}       Catenate      SEPARATOR=,      ${liststring_prs_invoice_detail}      ${liststring_eachproduct_incl_mullines}
      END
      ${liststring_prs_invoice_detail}       Replace String      ${liststring_prs_invoice_detail}       needdel,       ${EMPTY}      count=1
      Log       ${liststring_prs_invoice_detail}
      Return From Keyword      ${liststring_prs_invoice_detail}

Create json for each product in Invoice Details in case multi-lines
       [Arguments]         ${product_id}       ${product_type}      ${baseprice}      ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei}
       ${liststring_eachproduct_incl_mullines}     Set Variable      needdel
       FOR    ${item_num}        ${item_discount_value}       ${item_result_discountproduct}        ${item_discount_type}      ${item_imei}       IN ZIP       ${list_nums}       ${list_discount_product}        ${list_result_product_discount}        ${list_discount_type}       ${list_imei}
           ${item_result_discountproduct}=        Run Keyword If     '${product_type}' == 'none'    Set Variable      null       ELSE IF     '${item_discount_type}' == 'changedown'      Minus     0       ${item_result_discountproduct}     ELSE     Set Variable    ${item_result_discountproduct}
           ${item_discount_ratio}=       Run Keyword If    '${item_discount_type}' == 'dis'     Set Variable       ${item_discount_value}        ELSE      Set Variable      null
           ${item_imei}=      Run Keyword If    '${product_type}' == 'imei'       Set Variable    ${item_imei}      ELSE      Set Variable     ${EMPTY}
           ${item_imei_string}       Convert List to String    ${item_imei}
           ${payload_each_product}        StringFormat.Format String       {{"BasePrice":150000,"IsLotSerialControl":false,"IsRewardPoint":false,"Note":"","Price":{1},"ProductId":{0},"Quantity":{2},"ProductCode":"Combo30","SerialNumbers":"{5}","Discount":{3},"DiscountRatio":{4},"ProductName":"Set nước hoa Vial 06","SalePromotionId":null,"PriceByPromotion":null,"PromotionParentProductId":null,"ProductBatchExpireId":null,"CategoryId":795902,"Unit":"","Uuid":"","ProductWarranty":[]}}       ${product_id}      ${baseprice}       ${item_num}       ${item_result_discountproduct}         ${item_discount_ratio}        ${item_imei_string}
           Log        ${payload_each_product}
           ${liststring_eachproduct_incl_mullines}       Catenate      SEPARATOR=,      ${liststring_eachproduct_incl_mullines}      ${payload_each_product}
       END
       ${liststring_eachproduct_incl_mullines}       Replace String      ${liststring_eachproduct_incl_mullines}       needdel,       ${EMPTY}      count=1
       Log       ${liststring_eachproduct_incl_mullines}
       Return From Keyword      ${liststring_eachproduct_incl_mullines}

Get du no hoa don thr API
   [Arguments]    ${invoice_code}
   [Timeout]    5 mins
   ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
   ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${invoice_code}
   ${get_invoice_id}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
   ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
   ${get_khach_can_tra}    Get data from API    ${endpoint_invoice_by_id}    $.Total
   ${get_khachtt}    Get data from API    ${endpoint_invoice_by_id}    $.TotalPayment
   ${result_no_hd}     Minus    ${get_khach_can_tra}    ${get_khachtt}
   Return From Keyword    ${result_no_hd}

Get receipt number - method - amount in tab Lich su thanh toan hoa don thr API
    [Arguments]    ${input_ma_hd}
    [Timeout]    5 mins
    ${jsonpath_id_hd}    StringFormat.Format String    $..Data[?(@.Code =="{0}")].Id    ${input_ma_hd}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_id_hd}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_hd}
    ${endpoint_phieu_tt_hd}    StringFormat.Format String    ${endpoint_phieu_thanhtoan_hd}    ${get_id_hd}
    ${get_resp}    Get Request and return body    ${endpoint_phieu_tt_hd}
    ${get_ma_phieu_tt}    Get raw data from response json        ${get_resp}    $..Code
    ${get_phuongthuc_tt}    Get raw data from response json    ${get_resp}    $..Method
    ${get_tienthu_tt}    Get raw data from response json    ${get_resp}    $..Amount
    Return From Keyword    ${get_ma_phieu_tt}    ${get_phuongthuc_tt}    ${get_tienthu_tt}

Get paid value from invoice api
    [Arguments]    ${invoice_code}
    [Timeout]    5 mins
    ${endpoint_hoadon}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")]..Id    ${invoice_code}
    ${get_invoice_id}    Get data from API    ${endpoint_hoadon}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_khach_can_tra}    Get data from API    ${endpoint_invoice_by_id}    $.Total
    ${get_khachtt}    Get data from API    ${endpoint_invoice_by_id}    $.TotalPayment
    Return From Keyword    ${get_khach_can_tra}    ${get_khachtt}

Get seller name from invoice code
    [Arguments]    ${invoice_code}
    [Documentation]    Tên người bán
    [Timeout]    5 mins
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${get_invoice_id}    Get data from API by BranchID    ${BRANCH_ID}    ${endpoint_hoadon_by_branch}    ${jsonpath_invoice_id}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_nguoi_ban}    Get data from response json    ${get_resp}    $.SoldBy.GivenName
    Return From Keyword    ${get_nguoi_ban}

Get guarranty info frm invoice API
    [Arguments]    ${input_inv_id}    ${input_product_id}
    ${endpoint_warranty_detail}    StringFormat.Format String     ${endpoint_warranty_detail_in_invoice}    ${input_inv_id}    ${input_product_id}
    ${resp}   Get Request and return body    ${endpoint_warranty_detail}
    ${get_time_bh_in_order}    Get raw data from response json    ${resp}    $..Data[?(@.WarrantyType==1)].NumberTime
    ${get_timetype_bh_in_order}    Get raw data from response json    ${resp}    $..Data[?(@.WarrantyType==1)].TimeType
    ${get_time_bt_in_order}    Get data from response json    ${resp}    $..Data[?(@.WarrantyType==3)].NumberTime
    ${get_timetype_bt_in_order}    Get data from response json    ${resp}    $..Data[?(@.WarrantyType==3)].TimeType
    ${get_time_bh_in_order}   Remove Duplicates    ${get_time_bh_in_order}
    ${get_timetype_bh_in_order}   Remove Duplicates    ${get_timetype_bh_in_order}
    Return From Keyword    ${get_time_bh_in_order}    ${get_timetype_bh_in_order}    ${get_time_bt_in_order}    ${get_timetype_bt_in_order}

Get guarranty imei info frm invoice API
    [Arguments]    ${input_inv_id}    ${input_product_id}
    ${endpoint_warranty_detail}    StringFormat.Format String     ${endpoint_warranty_detail_in_invoice}    ${input_inv_id}    ${input_product_id}
    ${resp}   Get Request and return body    ${endpoint_warranty_detail}
    ${get_time_bh_in_order}    Get raw data from response json    ${resp}    $..Data[?(@.WarrantyType==1)].NumberTime
    ${get_timetype_bh_in_order}    Get raw data from response json    ${resp}    $..Data[?(@.WarrantyType==1)].TimeType
    ${get_time_bt_in_order}    Get data from response json    ${resp}    $..Data[?(@.WarrantyType==3)].NumberTime
    ${get_timetype_bt_in_order}    Get data from response json    ${resp}    $..Data[?(@.WarrantyType==3)].TimeType
    Return From Keyword    ${get_time_bh_in_order}    ${get_timetype_bh_in_order}    ${get_time_bt_in_order}    ${get_timetype_bt_in_order}

Get list guarranty info frm invoice API
    [Arguments]    ${input_inv_code}    ${list_product}
    ${list_time_bh_in_order}   Create List
    ${list_timetype_bh_order}   Create List
    ${list_time_bt_in_order}   Create List
    ${list_timetype_bt_in_order}   Create List
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${jsonpath_id_inv}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${input_inv_code}
    ${get_id_inv}    Get data from API    ${endpoint_hoadon_by_branch}    ${jsonpath_id_inv}
    ${get_list_product_id}    Get list product id thr API    ${list_product}
    FOR    ${product_id}   IN      @{get_list_product_id}
        ${get_time_bh_in_order}    ${get_timetype_bh_in_order}    ${get_time_bt_in_order}    ${get_timetype_bt_in_order}   Get guarranty info frm invoice API
        ...    ${get_id_inv}    ${product_id}
        Append To List     ${list_time_bh_in_order}    ${get_time_bh_in_order}
        Append To List     ${list_timetype_bh_order}    ${get_timetype_bh_in_order}
        Append To List     ${list_time_bt_in_order}    ${get_time_bt_in_order}
        Append To List     ${list_timetype_bt_in_order}    ${get_timetype_bt_in_order}
    END
    Return From Keyword     ${list_time_bh_in_order}     ${list_timetype_bh_order}     ${list_time_bt_in_order}     ${list_timetype_bt_in_order}

Get invoice code frm api
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_invoice_code}    Get data from API    ${endpoint_hoadon_by_branch}    $.Data[1]..Code
    Return From Keyword    ${get_invoice_code}

Get price book in invoice detail
    [Arguments]    ${input_ma_hd}
    [Timeout]    3 minutes
    ${get_id_hd}      Get invoice id    ${input_ma_hd}
    ${endpoint_invoice_detail}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_id_hd}
    ${get_resp}     Get Request and return body    ${endpoint_invoice_detail}
    ${get_ten_banggia}    Get data from response json       ${get_resp}    $.PriceBook..Name
    Return From Keyword    ${get_ten_banggia}

Get list invoice by current date
    [Timeout]    3 minutes
    ${date_current}   Get Current Date      result_format=%Y-%m-%d
    ${endpoint_invoice}    StringFormat.Format String    ${endpoint_list_invoice_currentdate}    ${BRANCH_ID}    ${date_current}
    ${endpoint_summary_invoice}   StringFormat.Format String    ${endpoint_summary_inv_currentdate}    ${BRANCH_ID}    ${date_current}
    ${get_list_invoice}    Get raw data from API    ${endpoint_invoice}    $.Data..Code
    ${get_summary_invoice}    Get data from API    ${endpoint_summary_invoice}    $.Total1Value
    Return From Keyword    ${get_list_invoice}    ${get_summary_invoice}

Get Thong tin don thuoc from invoice code
    [Arguments]    ${invoice_code}
    ${resp}   Get Request and return body    ${endpoint_hoadon_nhathuoc}
    ${jsonpath_madonthuoc}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Prescription.Code    ${invoice_code}
    ${jsonpath_bskd}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Prescription.Doctor.Name    ${invoice_code}
    ${jsonpath_cskb}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Prescription.Clinic.Name    ${invoice_code}
    ${jsonpath_tenbn}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Name   ${invoice_code}
    ${jsonpath_tuoibn}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Age    ${invoice_code}
    ${jsonpath_gioitinh}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Gender    ${invoice_code}
    ${jsonpath_cannang}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Weight    ${invoice_code}
    ${jsonpath_cmt}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.IdentityCard    ${invoice_code}
    ${jsonpath_bhyt}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.HealthInsuranceCard    ${invoice_code}
    ${jsonpath_diachi}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Address     ${invoice_code}
    ${jsonpath_nguoigiamho}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.Guardian    ${invoice_code}
    ${jsonpath_sdt}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Patient.PhoneNumber    ${invoice_code}
    ${jsonpath_chandoan}      StringFormat.Format String    $..Data[?(@.Code=='{0}')].Prescription.Description    ${invoice_code}
    ${get_madonthuoc}    Get data from response json    ${resp}    ${jsonpath_madonthuoc}
    ${get_bskd}    Get data from response json    ${resp}    ${jsonpath_bskd}
    ${get_cskb}    Get data from response json    ${resp}    ${jsonpath_cskb}
    ${get_tenbn}    Get data from response json    ${resp}    ${jsonpath_tenbn}
    ${get_tuoibn}    Get data from response json    ${resp}    ${jsonpath_tuoibn}
    ${get_gioitinh}    Get data from response json and return false value    ${resp}    ${jsonpath_gioitinh}
    ${get_cannang}    Get data from response json    ${resp}    ${jsonpath_cannang}
    ${get_cmt}    Get data from response json    ${resp}    ${jsonpath_cmt}
    ${get_bhyt}    Get data from response json    ${resp}    ${jsonpath_bhyt}
    ${get_diachi}    Get data from response json    ${resp}    ${jsonpath_diachi}
    ${get_nguoigiamho}    Get data from response json    ${resp}    ${jsonpath_nguoigiamho}
    ${get_sdt}    Get data from response json    ${resp}    ${jsonpath_sdt}
    ${get_chandoan}    Get data from response json    ${resp}    ${jsonpath_chandoan}
    Return From Keyword    ${get_madonthuoc}    ${get_bskd}    ${get_cskb}    ${get_tenbn}    ${get_tuoibn}   ${get_gioitinh}     ${get_cannang}      ${get_cmt}      ${get_bhyt}   ${get_diachi}   ${get_nguoigiamho}    ${get_sdt}    ${get_chandoan}

Assert infor invoice incase combine invoice
    [Arguments]   ${invoice_code}   ${invoice_code_1}     ${invoice_combine}    ${input_ma_dtgh}      ${message}
    ${endpoint_hoadon_by_branch}    StringFormat.Format String    ${endpoint_hoadon}    ${BRANCH_ID}
    ${get_resp_hd}    Get Request and return body    ${endpoint_hoadon_by_branch}
    ${jsonpath_invoice_id}    StringFormat.Format String    $..Data[?(@.Code=="{0}")].Id    ${invoice_code}
    ${jsonpath_invoice_id_1}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${invoice_code_1}
    ${jsonpath_hd_gop_id}    StringFormat.Format String    $..Data[?(@.Code == '{0}')].Id    ${invoice_combine}
    ${get_invoice_id}    Get data from response json    ${get_resp_hd}    ${jsonpath_invoice_id}
    ${get_invoice_id_1}    Get data from response json    ${get_resp_hd}    ${jsonpath_invoice_id_1}
    ${get_hd_gop_id}    Get data from response json    ${get_resp_hd}    ${jsonpath_hd_gop_id}
    ${endpoint_invoice}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_trangthai_hd}    Get data from API    ${endpoint_invoice}    $.StatusValue
    ${endpoint_invoice_1}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id_1}
    ${get_trangthai_hd_1}    Get data from API    ${endpoint_invoice_1}    $.StatusValue
    ${endpoint_hd_gop}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_hd_gop_id}
    ${get_ghi_chu}    Get data from API    ${endpoint_hd_gop}    $.Description
    ${get_ma_dtgh}      Get data from API    ${endpoint_hd_gop}    $..DeliveryInfo.PartnerCode
    Should Be Equal As Strings    ${get_ma_dtgh}    ${input_ma_dtgh}
    Should Be Equal As Strings    ${get_trangthai_hd}    Đã hủy
    Should Be Equal As Strings    ${get_trangthai_hd_1}    Đã hủy
    Should Be Equal As Strings    ${get_ghi_chu}    ${message}

Kiểm tra hoá đơn tạo thành công
    [Arguments]    ${invoice_code}    #ex mã đơn hàng = KOL1649310648905
    ${get_id_hd}    Get Hoá đơn id theo mã đơn hàng    ${invoice_code}
    Should Not Be Equal As Numbers    ${get_id_hd}     0

Get invoice omni id
    [Arguments]    ${invoice_code}
    ${jsonpath_id_hd}    catenate    $..Data[?(@.Code=='${invoice_code}')].Id
    ${get_id_hd}    Get data from API    ${endpoint_invoice_omni}    ${jsonpath_id_hd}  URL=${CHANNEL_API}
    Return From Keyword    ${get_id_hd}

Assert invoice omni succeed
    [Arguments]    ${invoice_code}
    ${get_id_hd}     Get invoice omni id   ${invoice_code}
    Should Not Be Equal As Strings       ${get_id_hd}     0

Assert values by invoice code
    [Arguments]     ${ma_hd_kv}   ${input_khachcantra}      ${input_tongtienhang}     ${input_makh}    ${input_khtt}      ${input_gghd}      ${input_trangthai}
    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}    Get invoice info incase discount by invoice code
    ...    ${ma_hd_kv}
    Should Be Equal As Numbers    ${get_khachcantra}    ${input_khachcantra}
    Should Be Equal As Numbers    ${get_tong_tien_hang}    ${input_tongtienhang}
    Should Be Equal As Numbers    ${get_khach_tt}    ${input_khtt}
    Should Be Equal As Strings    ${get_ma_kh_by_hd}    ${input_makh}
    Should Be Equal As Numbers    ${get_giamgia_hd}    ${input_gghd}
    Should Be Equal As Strings    ${get_trangthai}    ${input_trangthai}

Assert status by invoice code
    [Arguments]     ${ma_hd_kv}     ${input_trangthai}
    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}    Get invoice info incase discount by invoice code
    ...    ${ma_hd_kv}
    Should Be Equal As Strings    ${get_trangthai}    ${input_trangthai}

Assert values by invoice code until succeed
    [Arguments]     ${ma_hd_kv}   ${input_khachcantra}      ${input_tongtienhang}     ${input_makh}    ${input_khtt}      ${input_gghd}      ${input_trangthai}
    Wait Until Keyword Succeeds    5x     3s      Assert values by invoice code    ${ma_hd_kv}   ${input_khachcantra}      ${input_tongtienhang}     ${input_makh}    ${input_khtt}      ${input_gghd}      ${input_trangthai}

Assert delivery info by invoice code
    [Arguments]     ${ma_hd_kv}       ${input_dtgh}     ${input_ten_kh}     ${input_sdt}      ${input_diachi}     ${input_khuvuc}     ${input_phuongxa}     ${input_trangthai_gh}     ${input_trangthai_thuho}
    ${get_tennguoinhan_gh_in_hd}    ${get_dienthoai_gh_in_hd}    ${get_dia_chi_gh_in_hd}    ${get_khuvuc_gh_in_hd}    ${get_phuongxa_gh_in_hd}    ${get_nguoi_gh_in_hd}
    ...    ${get_ten_DTGH_in_hd}      ${get_trongluong_gh_in_hd}    ${get_phi_gh_in_hd}     ${get_trangthai_gh_in_hd}   ${get_trangthai_thuhotien}   Get delivery info frm invoice API    ${ma_hd_kv}
    Should Be Equal As Strings    ${get_ten_DTGH_in_hd}    ${input_dtgh}
    Should Be Equal As Strings    ${get_tennguoinhan_gh_in_hd}    ${input_ten_kh}
    Run Keyword If    '${input_sdt}'=='none'     Should Be Equal As Strings    ${get_dienthoai_gh_in_hd}   0       ELSE      Should Be Equal As Strings    ${get_dienthoai_gh_in_hd}    ${input_sdt}
    Should Be Equal As Strings    ${get_dia_chi_gh_in_hd}     ${input_diachi}
    Should Be Equal As Strings    ${get_khuvuc_gh_in_hd}    ${input_khuvuc}
    Should Be Equal As Strings    ${get_phuongxa_gh_in_hd}    ${input_phuongxa}
    Should Be Equal As Strings    ${get_trangthai_gh_in_hd}     ${input_trangthai_gh}
    Should Be Equal As Strings    ${get_trangthai_thuhotien}     ${input_trangthai_thuho}

Assert delivery info by invoice code until succeed
    [Arguments]     ${ma_hd_kv}       ${input_dtgh}     ${input_ten_kh}     ${input_sdt}      ${input_diachi}     ${input_khuvuc}     ${input_phuongxa}     ${input_trangthai_gh}     ${input_trangthai_thuho}
    Wait Until Keyword Succeeds    10x     12s      Assert delivery info by invoice code      ${ma_hd_kv}       ${input_dtgh}     ${input_ten_kh}     ${input_sdt}      ${input_diachi}     ${input_khuvuc}     ${input_phuongxa}     ${input_trangthai_gh}     ${input_trangthai_thuho}

Assert invoice info after execute
    [Arguments]    ${invoice_code}    ${input_ma_kh}    ${result_tongtienhang}    ${result_khachcantra}    ${actual_khtt}    ${result_discount_invoice}
    ${get_ma_kh_by_hd}    ${get_tong_tien_hang}    ${get_khach_tt}    ${get_giamgia_hd}    ${get_khachcantra}    ${get_trangthai}    Get invoice info incase discount by invoice code
    ...    ${invoice_code}
    Should Be Equal As Strings    ${get_ma_kh_by_hd}    ${input_ma_kh}
    Should Be Equal As Numbers    ${get_tong_tien_hang}    ${result_tongtienhang}
    Should Be Equal As Numbers    ${get_khachcantra}    ${result_khachcantra}
    Should Be Equal As Numbers    ${get_khach_tt}    ${actual_khtt}
    Should Be Equal As Numbers    ${get_giamgia_hd}    ${result_discount_invoice}
    Should Be Equal As Strings    ${get_trangthai}    Hoàn thành

Assert customer debit amount and general ledger after invoice execute
    [Arguments]    ${invoice_code}    ${input_khtt}    ${input_ma_kh}    ${result_nohientai}    ${result_tongban}     ${actual_khachtt}
    ${get_maphieu_soquy}    Get Ma Phieu Thu in So quy    ${invoice_code}
    Run Keyword If    '${input_khtt}' == '0'    Validate status in Tab No can thu tu khach if Invoice is not paid until success    ${input_ma_kh}    ${invoice_code}
    ...    ELSE    Validate status in Tab No can thu tu khach if Invoice is paid until success    ${input_ma_kh}    ${get_maphieu_soquy}    ${invoice_code}
    ${get_no_af_purchase}    ${get_tongban_af_purchase}    ${get_tongban_tru_trahang_af_purchase}    Get Customer Debt from API after purchase    ${input_ma_kh}    ${invoice_code}    ${actual_khachtt}
    Should Be Equal As Numbers    ${result_nohientai}    ${get_no_af_purchase}
    Should Be Equal As Numbers    ${result_tongban}    ${get_tongban_af_purchase}
    Run Keyword If    '${input_khtt}' == '0'    Validate So quy info from Rest API if Invoice is not paid    ${invoice_code}
    ...    ELSE    Validate So quy info from Rest API if Invoice is paid    ${get_maphieu_soquy}    ${actual_khachtt}

Post list invoice by invoice code thr API
    [Arguments]     ${invoice_code}
    [Timeout]    3 minutes
    ${filter_for_orm}     Set Variable    {"Code":"${invoice_code}","Description":"","DescriptionProduct":"","BranchIds":[${BRANCH_ID}],"PriceBookIds":[],"FromDate":null,"ToDate":null,"TimeRange":"month","InvoiceStatus":["3","1"],"UsingCod":[],"TableIds":[],"SalechannelIds":[],"StartDeliveryDate":null,"EndDeliveryDate":null,"UsingPrescription":2,"Prescription":"","Patient":"","Diagnosis":""}
    ${filter}   Set Variable      (substringof('${invoice_code}',Code) and BranchId eq ${BRANCH_ID} and PurchaseDate eq 'month' and (Status eq 3 or Status eq 1))
    ${payload}    Create Dictionary     $top=10         FiltersForOrm=${filter_for_orm}     $filter=${filter}
    Log    ${payload}
    Create Session    ali    ${API_URL}    cookies=${resp.cookies}    verify=True    debug=1   timeout=${timeout}     max_retries=${max_retries}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;charset=utf-8
    Create Session    lolo    ${API_URL}      cookies=${resp.cookies}   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_list_invoice}    data=${payload}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    Return From Keyword    ${resp.json()}

Get invoice summary infor by invoice code thr API
    [Arguments]     ${invoice_code}
    ${resp}     Post list invoice by invoice code thr API    ${invoice_code}
    ${get_ma_kh}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].Customer.Code
    ${get_tongtienhang}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].SubTotal
    ${get_giamgia_hd}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].Discount
    ${get_khachcantra}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].NewInvoiceTotal
    ${get_khachdatra}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].TotalPayment
    ${get_trangthai_hd}      Get data from response json    ${resp}    $.Data[?(@.Code=='${invoice_code}')].StatusValue
    Return From Keyword    ${get_ma_kh}     ${get_tongtienhang}   ${get_giamgia_hd}   ${get_khachcantra}    ${get_khachdatra}      ${get_trangthai_hd}

Assert invoice summary values after excute
    [Arguments]     ${invoice_code}      ${input_ma_kh}    ${input_tongtienhang}   ${input_giamgia_hd}     ${input_khachcantra}    ${input_khachdatra}   ${input_trangthai_hd}
    ${get_ma_kh}     ${get_tongtienhang}   ${get_giamgia_hd}   ${get_khachcantra}    ${get_khachdatra}      ${get_trangthai_hd}     Get invoice summary infor by invoice code thr API    ${invoice_code}
    Should Be Equal As Strings    ${input_ma_kh}    ${get_ma_kh}
    Should Be Equal As Numbers    ${input_tongtienhang}    ${get_tongtienhang}
    Should Be Equal As Numbers    ${input_giamgia_hd}    ${get_giamgia_hd}
    Should Be Equal As Numbers    ${input_khachcantra}    ${get_khachcantra}
    Should Be Equal As Numbers    ${input_khachdatra}    ${get_khachdatra}
    Should Be Equal As Strings    ${input_trangthai_hd}    ${get_trangthai_hd}

Assert invoice summary values until succeed
    [Arguments]     ${invoice_code}      ${input_ma_kh}    ${input_tongtienhang}   ${input_giamgia_hd}     ${input_khachcantra}    ${input_khachdatra}   ${input_trangthai_hd}
    Wait Until Keyword Succeeds    3x    3x    Assert invoice summary values after excute    ${invoice_code}      ${input_ma_kh}    ${input_tongtienhang}   ${input_giamgia_hd}     ${input_khachcantra}    ${input_khachdatra}   ${input_trangthai_hd}

Lấy danh sách hóa đơn lỗi
    [Arguments]    ${ma_hd_kv}=${EMPTY}
    ${invoice_filter}     set variable if    '${ma_hd_kv}'!='${EMPTY}'    &invoiceCode=${ma_hd_kv}      ${EMPTY}
    ${headers}          Create Dictionary    Authorization=${bearertoken}     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session      API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=        Get Request    API    /omnichannel/getChannelInvoiceSyncError?channelType=&skip=0&top=20&channelIds=${channel_id}&invoiceCode=${ma_hd_kv}&otherSearchTerm=&branchIds=&keySearchProduct=
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Đồng bộ lại hóa đơn lodate lỗi
    [Arguments]    ${ma_hd_kv}    ${so_luong}
    ${invoice_json}    Chọn số lượng lô cho hóa đơn   ${ma_hd_kv}  ${so_luong}
    ${new_json}    Catenate    {"channelId":"${channel_id}","Invoice":${invoice_json}}
    ${headers}     Create Dictionary    Authorization=${bearertoken}   Content-type=application/json  Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session    API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /omnichannel/reSyncInvoiceChannelError    data=${new_json}    headers=${headers}
    Log    ${response.request.body}
    Log    ${response.text}
    Log    ${response.status_code}
    Should Be Equal As Strings    ${response.status_code}    200

Đồng bộ lại danh sách hóa đơn lỗi
    [Arguments]     ${sync_hd_json}
    ${new_json}    catenate    {"Type": "2","Invoices":${sync_hd_json}}
    log    ${new_json}
    ${headers}     Create Dictionary    Authorization=${bearertoken}   Content-type=application/json  Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session    API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /omnichannel/reSyncChannelError    data=${new_json}    headers=${headers}
    Log    ${response.request.body}
    Log    ${response.text}
    log    ${response.status_code}
    Should Be Equal As Strings    ${response.status_code}    200

Chọn số lượng lô cho hóa đơn
    [Arguments]     ${ma_hd_kv}     ${so_luong}
    ${response}         Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    ${feejson_stt}      run keyword and return status     should contain      ${response.text}    "FeeJson":"{\\"FeeList\\":
    ${json}             run keyword if      '${feejson_stt}'=='True'     Sửa feejson trong hóa đơn lỗi    ${response}
    ...                 ELSE                evaluate        json.loads('''${response.text}''')    json
    ${batch}    create dictionary
    ...     Checked=${True}
    ...     Quantity=${so_luong}
    add object to json      ${json}     $..Data[?(@.Code=='${ma_hd_kv}')].InvoiceDetails[0].ProductBatchExpires[0]    ${batch}
    ${product_batch_expired_id}   catenate    ${response.json()['Data'][0]['InvoiceDetails'][0]['ProductBatchExpires'][0]['Id']}
    ${invoice_detail_extra}    create dictionary
    ...     ProductBatchExpireId=${product_batch_expired_id}
    add object to json      ${json}     $..Data[?(@.Code=='${ma_hd_kv}')].InvoiceDetails[0]    ${invoice_detail_extra}
    ${new_json}   get value from json     ${json}     $..Data[?(@.Code=='${ma_hd_kv}')]
    ${new_json}   evaluate        json.dumps(${new_json[0]})         json
    log     ${new_json}
    [Return]    ${new_json}

Sửa feejson trong hóa đơn lỗi
    [Arguments]     ${json_resp}
    ${json}   Delete Object From Json      ${json_resp.json()}	    $..FeeJson
    ${json}   Convert JSON To String       ${json}
    ${json}   replace string       ${json}   \\n     ${SPACE}
    ${json}   Evaluate        json.loads('''${json}''')    json
    ${fee_json}    catenate    ${json_resp.json()['Data'][0]['DeliveryDetail']['FeeJson']}
    ${batch}    create dictionary
    ...     FeeJson=${fee_json}
    ${json}     add object to json      ${json}     $..DeliveryDetail    ${batch}
    [Return]     ${json}

Đồng bộ lại hóa đơn imei lỗi
    [Arguments]    ${ma_hd_kv}
    ${invoice_json}    Chọn 1 imei cho hóa đơn   ${ma_hd_kv}
    ${new_json}    Catenate    {"channelId":"${channel_id}","Invoice":${invoice_json}}
    ${headers}     Create Dictionary    Authorization=${bearertoken}   Content-type=application/json  Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session    API    ${CHANNEL_API}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Post Request    API    /omnichannel/reSyncInvoiceChannelError    data=${new_json}    headers=${headers}
    Log    ${response.request.body}
    Log    ${response.text}
    Log    ${response.status_code}
    Should Be Equal As Strings    ${response.status_code}    200

Chọn 1 imei cho hóa đơn
    [Arguments]     ${ma_hd_kv}
    ${response}     Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    ${feejson_stt}      run keyword and return status     should contain      ${response.text}    "FeeJson":"{\\"FeeList\\":
    ${json}             run keyword if      '${feejson_stt}'=='True'     Sửa feejson trong hóa đơn lỗi    ${response}
    ...                 ELSE                evaluate        json.loads('''${response.text}''')    json
    ${imei}         catenate        ${response.json()['Data'][0]['InvoiceDetails'][0]['ProductSerials'][0]}
    ${imei_list}    create list     ${imei}
    ${imei_info}    create dictionary
    ...     SerialNumbers=${imei}
    ...     SelectSerial=${imei_list}
    add object to json      ${json}     $..Data[?(@.Code=='${ma_hd_kv}')].InvoiceDetails[0]   ${imei_info}
    ${new_json}   get value from json     ${json}     $..Data[?(@.Code=='${ma_hd_kv}')]
    ${new_json}   evaluate        json.dumps(${new_json[0]})         json
    log     ${new_json}
    [Return]    ${new_json}

Get thông tin hàng hóa trong hóa đơn
    [Arguments]    ${invoice_code}
    ${headers}        Create Dictionary      Authorization=${bearertoken}   Content-type=application/json  Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session    lolo       ${API_REQUEST_URL}       headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${id_hd}          Get Invoice Id         ${invoice_code}
    ${response}        Get Request    lolo    /invoices/${id_hd}/details?format=json&Includes=ProductName&Includes=ProductSName&Includes=ProductCode&Includes=SubTotal&Includes=Product&ForSale=true&Includes=ProductBatchExpire&Includes=ProductFormulaHistories&%24inlinecount=allpages
    Log    ${response.text}
    Log    ${response.status_code}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]          ${response}

Kiểm tra hóa đơn tồn tại bảo hành bảo trì
    [Arguments]    ${ma_hd_kv}
    ${response}                     Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${use_warrenty}                 get value from json      ${response.json()}       $..UseWarranty
    should be true                  ${use_warrenty}
    list should not contain value   ${use_warrenty}     ${False}