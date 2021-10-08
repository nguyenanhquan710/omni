*** Variables ***
${checkbox_loai_hh_variable}    //ul[@class='pretty-checkbox-mobile']//label[contains(text(),'{0}')]/../a
${checkbox_tonkho_variable}    //article[@class='boxLeft uln leftStatus']//ul[@class='pretty-radio-mobile']//label[contains(text(),'{0}')]/../a
${checkbox_trangthai_variable}    //article[@class='boxLeft reportHide uln sortTime sortView']//*[contains(text(),'{0}')]/../a
${checkbox_loc_theo_tichdiem}    //article[h3[contains(text(), 'Lọc theo tích điểm ')]]//ul[@class='pretty-radio-mobile']//label[contains(text(),'{0}')]/../a
${textcell_nhomhang}    //ul[@class='k-group k-treeview-lines']//li//span[contains(@class, 'nametreeview') and text()='{0}']
${textbox_search_nhomhang}    //aside[@class='boxLeftC']//input[@placeholder='Tìm kiếm nhóm hàng']
${hang_hoa_table}    //*[@id="products"]
${search_mahang_tenHang}     //div[@class="input-group"]/input[@type="text"]
${cap_nhat_btn_hh}    //*[@id="tabstrip-1"]/div[2]/a[1]/i
${sua_hh_ma_hang}    //input[@kv-valid-special-chars="Mã hàng"]
${edit_hh_save}    //*[@id="product-addnew"]/div/a[1]
${hh_lien_ket_kenh_ban}    //span[@class="k-link"][text()="Liên kết kênh bán"]
${lien_ket_kenh_ban_lazada}    //*[@id="tabstrip-9"]/div[2]
${lien_ket_kenh_ban_sendo}    //*[@id="tabstrip-9"]/div[4]
${delete_hang_lien_ket_btn}    //*[@id="grdChannelProduct"]/div[2]/table/tbody/tr/td[3]/div[2]/div/div/div[2]/a
${cap_nhat_ket_noi_hh}    //*[@id="posSettingTabs-14"]/kv-shop-info/section[2]/div[2]/button/i
${chon_hang_lien_ket}    //span[@class="txtGray cursor ng-binding"][text()="Chọn hàng liên kết"]
${input_chon_hang_lk}    //input[@type="text" and @placeholder="Tìm hàng hóa theo mã, tên hàng"]
#thêm hàng hoá popup
${input_ma_hang_hoa_xpath}    //input[@type="text" and @kv-valid-special-chars="Mã hàng"]
${input_ten_hang_hoa_xpath}    //input[@type="text" and @kv-valid-special-chars="Tên hàng"]
${save_them_hang_hoa}    //*[@id="product-add"]/div/a[1]

${delete_goods_btn}    //a[@ng-click="DeleteProduct(dataItem)"]
${confirm_delete_goods}    //div[@class="k-overlay"]/following::button[@class="btn-confirm btn btn-success"]