//
//  TagSelectionVC.swift
//  iTask
//
//  Created by Intelli on 2019-11-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift

class TagSelectionVC: UIViewController, UITableViewDelegate, UITableViewDataSource, TagListViewDelegate, UISearchBarDelegate {
    
    @IBOutlet weak var tblTagList: UITableView!
    @IBOutlet var vw_Header: UIView!
    @IBOutlet var vw_AddTagContainer: UIView!
    @IBOutlet var txtTagName: UITextField!
    @IBOutlet var vw_clearBG: UIView!
    @IBOutlet var cns_txtTagName_height: NSLayoutConstraint!
    @IBOutlet var cns_TagView_height: NSLayoutConstraint!
    @IBOutlet var tagsView: TagListView!
    @IBOutlet var scrBar: UISearchBar!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet var lblTitle: UILabel!

    let appDel = UIApplication.shared.delegate as! AppDelegate
    //var selectedTagIndex : [Int] = []
    var arTagList : [clsTags] = []
    var arCurrentTags : [String] = []
    var SearchedTags : [clsTags] = []
    var isInSearchMode = false
    var CalledFrom = ""
    var PrjId = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblTagList.register(UINib(nibName: "ContactListingTblCell", bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
        
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        self.CallListTagsService()
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
                   self.cns_txtTagName_height.constant = 45
        }
        
        if(self.CalledFrom == "Edit" || self.CalledFrom == "QuickEdit")
        {
            self.lblTitle.text = "MANAGE TAG"
        }
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
                
        self.txtTagName.attributedPlaceholder = NSAttributedString(string: "Type tag name",
                                                                        attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.txtaddTaskColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)])
            
        
            self.tagsView.tagBackgroundColor = .black
            self.tagsView.cornerRadius = 4
            self.tagsView.paddingY = 6
            self.tagsView.paddingX = 6
            self.tagsView.marginY = 10
            self.tagsView.marginX = 7
            self.tagsView.textColor = .white
            self.tagsView.textFont  = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22.0)! : UIFont(name: "Helvetica", size: 17.0)!
        
       
        // Do any additional setup after loading the view.
    }
   
    func setExistingTags()
    {
        for currentTag in arCurrentTags
        {
            if(self.arTagList.contains(where: { $0.TagName.lowercased() == currentTag.lowercased()}))
            {
                let indx = self.arTagList.firstIndex(where: { $0.TagName.lowercased() == currentTag.lowercased()})!
                let tVw = self.tagsView.addTag(currentTag)
                tVw.tag = indx + 1
                tVw.onTap = { tagView in
                    // self.selectedTagIndex.remove(at: self.selectedTagIndex.firstIndex(of: tagView.tag - 1)!)
                        //.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                     self.tagsView.removeTagView(tagView)
                     self.tblTagList.reloadData()
                     self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                }
                                  
                //self.selectedTagIndex.append(indx)
            }
            else
            {
                self.tagsView.addTag(currentTag).onTap = { tagView in
                                           self.tagsView.removeTagView(tagView)
                                           self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                         }
            }
        }
        self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
    }
    
    override func viewWillAppear(_ animated: Bool) {
           super.viewWillAppear(animated)
           
           // CommonUtility.shared.setStatusBarAppearance()
           
           IQKeyboardManager.shared.enable = false
           IQKeyboardManager.shared.enableAutoToolbar = false
           NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillAppear(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
       }
       
       override func viewWillDisappear(_ animated: Bool) {
           super.viewWillDisappear(animated)
           
           IQKeyboardManager.shared.enable = true
           IQKeyboardManager.shared.enableAutoToolbar = true
           NotificationCenter.default.removeObserver(self, name:  UIResponder.keyboardWillShowNotification, object: nil)
           NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification , object: nil)
       }
    
     @IBAction func btnCancelClicked(_ sender: Any)
     {
          self.navigationController?.popViewController(animated: false)
     }
      
     @IBAction func btnDoneClicked(_ sender: Any)
     {
        if(self.CalledFrom == "QuickEdit")
        {
            self.callAddTagService()
        }
        else
        {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectTagSelectionDone), object: nil, userInfo: ["Custom":  self.tagsView.tagViews])
        }
        self.navigationController?.popViewController(animated: false)
     }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.isInSearchMode) ? self.SearchedTags.count : self.arTagList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         return 54
    }
       
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ContactListingTblCell", for: indexPath) as! ContactListingTblCell
        cell.selectionStyle = .none
        cell.cns_btnSelectWidth.constant = 24
        cell.btnSelection.tag = indexPath.row
        cell.btnSelection.addTarget(self, action: #selector(contactSelectionDone), for: .touchUpInside)
        cell.cns_iconHeight.constant = 32
        cell.imgIcon.image = UIImage(named: "icon_list_tags")
        cell.cns_TitleLeftMargin.constant = 16
        cell.cns_IconLeftMargin.constant = 16
        
        let tgName = (self.isInSearchMode) ? self.SearchedTags[indexPath.row].TagName : self.arTagList[indexPath.row].TagName
        
        if(self.tagsView.tagViews.map({ $0.title(for: .normal)?.lowercased() }).contains(tgName?.lowercased()))
        //if(self.selectedTagIndex.contains(indexPath.row))
        {
            cell.btnSelection.isSelected = true
        }
        else
        {
            cell.btnSelection.isSelected = false
        }
                
        cell.lblTitle.text = tgName
        cell.lblTitle.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 23)! : UIFont(name: "Helvetica-Bold", size: 18)!)
        return cell
    }
    
    @objc func contactSelectionDone(_ sender: UIButton)
    {
//        let tblCell = self.tblTagList.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as! ContactListingTblCell
//        tblCell.btnSelection.isSelected = !tblCell.btnSelection.isSelected
        self.addOrRemoveTag(indx : sender.tag)
        self.tblTagList.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
       
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        self.addOrRemoveTag(indx : indexPath.row)
        self.tblTagList.reloadRows(at: [indexPath], with: .none)
    }

    func addOrRemoveTag(indx : Int)
    {
        
         var actualIndex = indx
         let tgName = (self.isInSearchMode) ? self.SearchedTags[actualIndex].TagName : self.arTagList[actualIndex].TagName
         if(self.isInSearchMode)
         {
            let ofArr = self.arTagList.enumerated().filter({ $0.element.TagName.lowercased() == tgName!.lowercased()}).map({ $0.offset })
               actualIndex = ofArr[0]
         }
        
           if(self.tagsView.tagViews.filter({ $0.title(for: .normal)?.lowercased() == "\(tgName!.lowercased())" }).count > 0)
           {
            self.tagsView.tagViews.filter({ $0.title(for: .normal)?.lowercased() == "\(tgName!.lowercased())" }).forEach({ self.tagsView.removeTagView($0) })
               //self.selectedTagIndex.remove(at: self.selectedTagIndex.firstIndex(of: actualIndex)!)
           }
           else
           {
            
              let tVw = self.tagsView.addTag("\(tgName!)")
              tVw.tag = actualIndex + 1
              tVw.onTap = { tagView in
                              // self.selectedTagIndex.remove(at: self.selectedTagIndex.firstIndex(of: tagView.tag - 1)!)
                               //self.tblTagList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                               self.tagsView.removeTagView(tagView)
                               self.tblTagList.reloadData()
                               self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                            }
            
              //self.selectedTagIndex.append(actualIndex)
           }
           self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
    }
    
    @IBAction func btnAddTag_Clicked(_ sender: Any)
    {
        self.txtTagName.becomeFirstResponder()
        self.vw_Header.isUserInteractionEnabled = false
        self.vw_clearBG.isHidden = false
        self.view.addSubview(self.vw_AddTagContainer)
    }
    
    @IBAction func btnAddTagSubmit_Clicked(_ sender: Any)
    {
        
        if(self.txtTagName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            self.showMessageAlert(message: "Please enter Tag Name.")
        }
        else if(self.tagsView.tagViews.map({ $0.title(for: .normal)?.lowercased() }).contains(self.txtTagName.text!.lowercased()))
        {
            self.showMessageAlert(message: "Tag already added.")
        }
        else
        {
            if(self.arTagList.contains(where: { $0.TagName.lowercased() == self.txtTagName.text!.lowercased()}))
            {
               let indx = self.arTagList.firstIndex(where: { $0.TagName.lowercased() == self.txtTagName.text!.lowercased()})!
                
               let tVw = self.tagsView.addTag(self.arTagList[indx].TagName)
               tVw.tag = indx + 1
               tVw.onTap = { tagView in
                   // self.selectedTagIndex.remove(at: self.selectedTagIndex.firstIndex(of: tagView.tag - 1)!)
                       //.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                    self.tagsView.removeTagView(tagView)
                    self.tblTagList.reloadData()
                    self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
               }
                self.tblTagList.reloadData()
               //self.selectedTagIndex.append(indx)
            }
            else
            {
                self.tagsView.addTag(self.txtTagName.text!).onTap = { tagView in
                              //print("tagview text is \(tagView.title(for: .normal)!)")
                              self.tagsView.removeTagView(tagView)
                              //self.setTagContainerFrame()
                              self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                }
            }
            
            self.vw_Header.isUserInteractionEnabled = true
            self.vw_clearBG.isHidden = true
            self.vw_AddTagContainer.removeFromSuperview()
            self.txtTagName.text = ""
            self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
        }
    }
    
    @IBAction func btnAddTagCancel_Clicked(_ sender: Any)
    {
       self.vw_Header.isUserInteractionEnabled = true
       self.vw_clearBG.isHidden = true
       self.vw_AddTagContainer.removeFromSuperview()
       self.txtTagName.text = ""
    }
    
    @objc
    func keyboardWillAppear(notification: NSNotification?) {
        
        guard let keyboardFrame = notification?.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
            return
        }
        var keyboardHeight: CGFloat = 256.0
        if #available(iOS 11.0, *) {
            keyboardHeight = keyboardFrame.cgRectValue.height - self.view.safeAreaInsets.bottom
        } else {
            keyboardHeight = keyboardFrame.cgRectValue.height
        }

        if #available(iOS 11.0, *) {
            self.vw_AddTagContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddTagContainer.frame.size.height - keyboardHeight - self.view.safeAreaInsets.bottom , width: self.view.frame.size.width, height: self.vw_AddTagContainer.frame.size.height)
        } else {
             self.vw_AddTagContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddTagContainer.frame.size.height - keyboardHeight , width: self.view.frame.size.width, height: self.vw_AddTagContainer.frame.size.height)
        }
       // self.vw_containerAddTask.autoresizingMask = .flexibleHeight

        let path = UIBezierPath(roundedRect:self.vw_AddTagContainer.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_AddTagContainer.layer.mask = maskLayer
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            self.scrBar.resignFirstResponder()
    }
        
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            self.isInSearchMode = false
            self.scrBar.resignFirstResponder()
            self.scrBar.text = ""
            self.tblTagList.reloadData()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        //if(searchText.replacingOccurrences(of: " ", with: "").count == 0)
        if(searchText.count > 0)
        {
            self.SearchedTags = self.arTagList.filter({ $0.TagName.lowercased().contains(searchText.lowercased())})
            self.isInSearchMode = true
            self.tblTagList.reloadData()
        }
        else
        {
            self.SearchedTags = self.arTagList
            self.tblTagList.reloadData()
        }
//        else
//        {
//           self.isInSearchMode = false
//           self.scrBar.resignFirstResponder()
//           self.tblContactList.reloadData()
//        }
    }
    
    func CallListTagsService()
    {
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_tags_api, parameters: nil) { (response) in
            
           self.view.isUserInteractionEnabled = true
           self.act_indicator.stopAnimating()
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    self.arTagList.append(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.compactMap(clsTags.init))
                    self.tblTagList.reloadData()
                }
                else
                {
                   // self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                //self.showMessageAlert(message: response.error!.localizedDescription)
               // self.lblErrorMessage.text = response.error!.localizedDescription
            }
            self.setExistingTags()
        }
    }
    
    func callAddTagService()
    {
       var TagNames = ""
       let TArray = self.tagsView.tagViews.map({ $0.title(for: .normal) }) as! [String]
       if(TArray.count > 0)
       {
            TagNames = TArray.joined(separator: ",")
       }
        
       self.view.isUserInteractionEnabled = false
       self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.add_tag_api, parameters: [AddEditTagKeys.keyTagName : TagNames, AddEditTagKeys.keyProjectTaskId : self.PrjId]) { (response) in
          
           self.view.isUserInteractionEnabled = true
           self.act_indicator.stopAnimating()
      
           if (response.error == nil)
           {
               if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
               {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTagsDone), object: nil, userInfo: ["Custom":  TagNames, PushNotificationKeysConstant.keyTaskId : self.PrjId])
                    if(response.result[MainResponseCodeConstant.keyTagsList].arrayValue.count > 0)
                    {
                        AppDelegate.sharedDelegate().arTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                        AppDelegate.sharedDelegate().arDashboardTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                    }
               }
               else
               {
                    self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
               }
           }
           else
           {
                self.showMessageAlert(message: response.error!.localizedDescription)
           }
       }
    }
}
