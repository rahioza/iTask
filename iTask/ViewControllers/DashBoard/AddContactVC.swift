//
//  AddContactVC.swift
//  iTask
//
//  Created by Intelli on 2019-11-25.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import Contacts

class AddContactVC: UIViewController, UITableViewDelegate, UITableViewDataSource, TagListViewDelegate, UISearchBarDelegate {
    
    @IBOutlet weak var tblContactList: UITableView!
    @IBOutlet var vw_Header: UIView!
    @IBOutlet var vw_AddCntContainer: UIView!
    @IBOutlet var txtContactName: UITextField!
    @IBOutlet var vw_clearBG: UIView!
    @IBOutlet var cns_txtContactName_height: NSLayoutConstraint!
    @IBOutlet var cns_TagView_height: NSLayoutConstraint!
    @IBOutlet var tagsView: TagListView!
    @IBOutlet var scrBar: UISearchBar!
    @IBOutlet var lblTitle: UILabel!

    //let appDel = UIApplication.shared.delegate as! AppDelegate
    //var selectedContactIndex : [Int] = []
    var arCurrentTags : [String] = []
    var arOnlyEmailIds : [String] = []
    var arPhoneEmailIds : [String] = []
    var arInteractedContacts : [clsInteractedMembers] = []
    var arSearchedInteractedContacts : [clsInteractedMembers] = []
    var isInSearchMode = false
    var CalledFrom = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblContactList.register(UINib(nibName: "ContactListingTblCell", bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
                   self.cns_txtContactName_height.constant = 45
        }
        
        if(self.CalledFrom == "Edit")
        {
            self.lblTitle.text = "MANAGE PEOPLE"
        }
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
        
        self.txtContactName.attributedPlaceholder = NSAttributedString(string: "Type email",
                                                                        attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.txtaddTaskColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)])
            
        
            self.tagsView.tagBackgroundColor = .black
            self.tagsView.cornerRadius = 4
            self.tagsView.paddingY = 6
            self.tagsView.paddingX = 6
            self.tagsView.marginY = 10
            self.tagsView.marginX = 7
            self.tagsView.textColor = .white
            self.tagsView.textFont  = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22.0)! : UIFont(name: "Helvetica", size: 17.0)!
        
            self.setExistingTags()
        
            NotificationCenter.default.addObserver(self, selector: #selector(PhoneContactSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddPhoneCntSelectionDone), object: nil)
             // Do any additional setup after loading the view.
    }
        
     func setExistingTags()
     {
         for currentTag in arOnlyEmailIds
         {
            if(self.arInteractedContacts.filter({$0.Email.lowercased() == currentTag.lowercased() }).count > 0 )
             {
                let ofArr = self.arInteractedContacts.enumerated().filter({ $0.element.Email.lowercased() == currentTag.lowercased() }).map({ $0.offset })
                
                let indx = ofArr[0]
                let tVw = self.tagsView.addTag("\(self.arInteractedContacts[indx].Name!)")
                 tVw.tag = indx + 1
                 tVw.onTap = { tagView in
                      //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                      self.tblContactList.reloadData()
                      //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                      self.tagsView.removeTagView(tagView)
                    
                      let StrEmailId = self.arInteractedContacts[tagView.tag - 1].Email!
                    
                    if(self.arOnlyEmailIds.map({$0.lowercased()}).contains(StrEmailId.lowercased()))
                      {
                            self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
                      }
                    
                      self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                 }
                 //self.selectedContactIndex.append(indx)
             }
             else
             {
                 self.tagsView.addTag(currentTag).onTap = { tagView in
                                            self.tagsView.removeTagView(tagView)
                    if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(tagView.title(for: .normal)!.lowercased()))
                                            {
                                                self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: tagView.title(for: .normal)!)!)
                                            }
                                            self.tblContactList.reloadData()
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
          NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectCntSelectionDone), object: nil, userInfo: ["Custom":  self.tagsView.tagViews,"OnlyEmailIds":  self.arOnlyEmailIds])
          self.navigationController?.popViewController(animated: false)
     }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.isInSearchMode) ? self.arSearchedInteractedContacts.count : self.arInteractedContacts.count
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
        
        let emailCnt = (self.isInSearchMode) ? self.arSearchedInteractedContacts[indexPath.row] : self.arInteractedContacts[indexPath.row]
        //let CntEmail = emailCnt.emailAddresses.first?.value as String? ?? ""
        
        
        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(emailCnt.Email.lowercased()))
        {
            cell.btnSelection.isSelected = true
        }
        else
        {
            cell.btnSelection.isSelected = false
        }
        
        
        cell.lblTitle.text = emailCnt.Name
        cell.lblTitle.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 23)! : UIFont(name: "Helvetica-Bold", size: 18)!)
        return cell
    }
    
    @objc func PhoneContactSelected(notification : NSNotification)
    {
        self.arPhoneEmailIds = notification.userInfo!["OnlyEmailIds"] as! [String]
//        let arTags = notification.userInfo!["Custom"] as! [TagView]
//        let TArray = arTags.map({ $0.title(for: .normal) }) as! [String]
        if(arPhoneEmailIds.count > 0)
        {
//            self.lblContactNames.setTitle(TArray.joined(separator: ","), for: .normal)
//            self.lblContactNames.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
            
            
            for EId in self.arPhoneEmailIds
            {
                if(!self.arOnlyEmailIds.contains(EId))
                {
                    if(self.arInteractedContacts.filter({$0.Email.lowercased() == EId.lowercased() }).count > 0 )
                    {
                            let ofArr = self.arInteractedContacts.enumerated().filter({ String($0.element.Email).lowercased() == EId.lowercased() }).map({ $0.offset })
                                   
                            let indx = ofArr[0]
                            self.arOnlyEmailIds.append(self.arInteractedContacts[indx].Email)
                            let tVw = self.tagsView.addTag("\(self.arInteractedContacts[indx].Name!)")
                            tVw.tag = indx + 1
                            tVw.onTap = { tagView in
                              
                                 let StrEmailId = self.arInteractedContacts[tagView.tag - 1].Email!
                               
                                if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(StrEmailId.lowercased()))
                                 {
                                       self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
                                 }
                                
                                self.tblContactList.reloadData()
                                self.tagsView.removeTagView(tagView)
                                self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                            }
                        self.tblContactList.reloadData()
                    }
                    else
                    {
                        self.arOnlyEmailIds.append(EId)
                        self.tagsView.addTag(EId).onTap = { tagView in
                                      
                                  self.tagsView.removeTagView(tagView)
                            if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(tagView.title(for: .normal)!.lowercased()))
                                  {
                                        self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: tagView.title(for: .normal)!)!)
                                  }
                                  self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                        }
                    }
                    self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                }
            }
        }
    }
    
    @objc func contactSelectionDone(_ sender: UIButton)
    {
//        let tblCell = self.tblContactList.cellForRow(at: IndexPath(row: sender.tag, section: 0)) as! ContactListingTblCell
//        tblCell.btnSelection.isSelected = !tblCell.btnSelection.isSelected
        self.addOrRemoveTag(indx : sender.tag)
        self.tblContactList.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
       
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        self.addOrRemoveTag(indx : indexPath.row)
        self.tblContactList.reloadRows(at: [indexPath], with: .none)
    }

    func addOrRemoveTag(indx : Int)
    {
           var actualIndex = indx
           let emailCnt = (self.isInSearchMode) ? self.arSearchedInteractedContacts[indx] : self.arInteractedContacts[indx]
           let currString = emailCnt.Email
            //emailCnt.emailAddresses.first?.value as String? ?? ""
           if(self.isInSearchMode)
           {
                let ofArr = self.arInteractedContacts.enumerated().filter({ String($0.element.Email).lowercased() == currString!.lowercased() }).map({ $0.offset })
                actualIndex = ofArr[0]
           }
        
           
           if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(currString!.lowercased()))
           //if(self.selectedContactIndex.contains(indx))
           //if(self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).count > 0)
           {
               self.tagsView.tagViews.filter({ $0.tag == actualIndex + 1 }).forEach({ self.tagsView.removeTagView($0) })
               //self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).forEach({ self.tagsView.removeTagView($0) })
               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: indx)!)
               //if(self.arOnlyEmailIds.contains(currString))
               //{
               self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: currString!)!)
               //}
           }
           else
           {
                       
              let tVw = self.tagsView.addTag(("\(emailCnt.Name!)"))
              tVw.tag = actualIndex + 1
              tVw.onTap = { tagView in
                               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                               //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)

                               let StrEmailId = self.arInteractedContacts[tagView.tag - 1].Email!
                                //emailAddresses.first?.value as String? ?? ""
                
                                if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(StrEmailId.lowercased()))
                               {
                                    self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
                               }
                               self.tagsView.removeTagView(tagView)
                               self.tblContactList.reloadData()
                
                               self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                
                          }
            self.arOnlyEmailIds.append(currString!)
              //self.selectedContactIndex.append(indx)
           }
           self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
    }
    
    @IBAction func btnAddContact_Clicked(_ sender: Any)
    {
        self.txtContactName.becomeFirstResponder()
        self.vw_Header.isUserInteractionEnabled = false
        self.vw_clearBG.isHidden = false
        self.view.addSubview(self.vw_AddCntContainer)
    }
    
    @IBAction func btnAddPhoneContact_Clicked(_ sender: Any)
    {
       let AddPhoneContactVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddPhoneContactVC") as! AddPhoneContactVC
//       AddPhoneContactVC.arOnlyEmailIds = self.arPhoneEmailIds
//       if(self.lblContactNames.title(for: .normal) != "No Member")
//       {
//            AddContactVC.arCurrentTags = self.lblContactNames.title(for: .normal)!.split(separator: ",").map(String.init)
//       }
       self.navigationController?.pushViewController(AddPhoneContactVC, animated: false)
    }
    
    @IBAction func btnAddContactSubmit_Clicked(_ sender: Any)
    {
        
        if(self.txtContactName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            self.showMessageAlert(message: "Please enter Email ID.")
        }
        else if(!self.txtContactName.isValidEmail())
        {
            self.showMessageAlert(message: "Please enter valid Email ID.")
        }
        else if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(self.txtContactName.text!.lowercased()))
        {
            self.showMessageAlert(message: "Contact already added.")
        }
        else
        {
            
            if(self.arInteractedContacts.filter({$0.Email.lowercased() == self.txtContactName.text!.lowercased() }).count > 0 )
            {
                    let ofArr = self.arInteractedContacts.enumerated().filter({ String($0.element.Email).lowercased() == self.txtContactName.text!.lowercased() }).map({ $0.offset })
                           
                    let indx = ofArr[0]
                    self.arOnlyEmailIds.append(self.arInteractedContacts[indx].Email)
                    let tVw = self.tagsView.addTag("\(self.arInteractedContacts[indx].Name!)")
                    tVw.tag = indx + 1
                    tVw.onTap = { tagView in
                      
                         let StrEmailId = self.arInteractedContacts[tagView.tag - 1].Email!
                       
                        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(StrEmailId.lowercased()))
                         {
                               self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
                         }
                        
                        self.tblContactList.reloadData()
                        self.tagsView.removeTagView(tagView)
                        self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                    }
                self.tblContactList.reloadData()
            }
            else
            {
                self.arOnlyEmailIds.append(self.txtContactName.text!)
                self.tagsView.addTag(self.txtContactName.text!).onTap = { tagView in
                              
                          self.tagsView.removeTagView(tagView)
                    if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(tagView.title(for: .normal)!.lowercased()))
                          {
                                self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: tagView.title(for: .normal)!)!)
                          }
                          self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                }
            }
            
            
            self.vw_Header.isUserInteractionEnabled = true
            self.vw_clearBG.isHidden = true
            self.vw_AddCntContainer.removeFromSuperview()
            self.txtContactName.text = ""
            self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
        }
    }
    
    @IBAction func btnAddContactCancel_Clicked(_ sender: Any)
    {
       self.vw_Header.isUserInteractionEnabled = true
       self.vw_clearBG.isHidden = true
       self.vw_AddCntContainer.removeFromSuperview()
       self.txtContactName.text = ""
    }
    
    @objc func keyboardWillAppear(notification: NSNotification?) {
        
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
            self.vw_AddCntContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddCntContainer.frame.size.height - keyboardHeight - self.view.safeAreaInsets.bottom , width: self.view.frame.size.width, height: self.vw_AddCntContainer.frame.size.height)
        } else {
             self.vw_AddCntContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddCntContainer.frame.size.height - keyboardHeight , width: self.view.frame.size.width, height: self.vw_AddCntContainer.frame.size.height)
        }
       // self.vw_containerAddTask.autoresizingMask = .flexibleHeight

        let path = UIBezierPath(roundedRect:self.vw_AddCntContainer.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_AddCntContainer.layer.mask = maskLayer
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        self.scrBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        self.isInSearchMode = false
        self.scrBar.resignFirstResponder()
        self.scrBar.text = ""
        self.tblContactList.reloadData()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        //if(searchText.replacingOccurrences(of: " ", with: "").count == 0)
        if(searchText.count > 0)
        {
            self.arSearchedInteractedContacts = self.arInteractedContacts.filter({ $0.Email.lowercased().contains(searchText.lowercased()) })
            self.isInSearchMode = true
            self.tblContactList.reloadData()
        }
        else
        {
            self.arSearchedInteractedContacts = self.arInteractedContacts
            self.tblContactList.reloadData()
        }
//        else
//        {
//           self.isInSearchMode = false
//           self.scrBar.resignFirstResponder()
//           self.tblContactList.reloadData()
//        }
    }
}
