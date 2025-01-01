//
//  AddPhoneContactVC.swift
//  iTask
//
//  Created by Intelli on 2020-05-20.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import Contacts

class AddPhoneContactVC: UIViewController, UITableViewDelegate, UITableViewDataSource, TagListViewDelegate, UISearchBarDelegate {
    
    @IBOutlet weak var tblContactList: UITableView!
    @IBOutlet var vw_Header: UIView!
    @IBOutlet var cns_TagView_height: NSLayoutConstraint!
    @IBOutlet var tagsView: TagListView!
    @IBOutlet var scrBar: UISearchBar!
    @IBOutlet var lblTitle: UILabel!

    let appDel = UIApplication.shared.delegate as! AppDelegate
    //var selectedContactIndex : [Int] = []
    //var arCurrentTags : [String] = []
    var arOnlyEmailIds : [String] = []
    var SearchedEmailContacts : [CNContact] = []
    var isInSearchMode = false
    //var CalledFrom = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblContactList.register(UINib(nibName: "PhoneContactListingTblCell", bundle: nil), forCellReuseIdentifier: "PhoneContactListingTblCell")
      
//        if(self.CalledFrom == "Edit")
//        {
//            self.lblTitle.text = "MANAGE PEOPLE"
//        }
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
    
        self.tagsView.tagBackgroundColor = .black
        self.tagsView.cornerRadius = 4
        self.tagsView.paddingY = 6
        self.tagsView.paddingX = 6
        self.tagsView.marginY = 10
        self.tagsView.marginX = 7
        self.tagsView.textColor = .white
        self.tagsView.textFont  = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22.0)! : UIFont(name: "Helvetica", size: 17.0)!
    
        //self.setExistingTags()
             // Do any additional setup after loading the view.
    }
        
     func setExistingTags()
     {
         for currentTag in arOnlyEmailIds
         {
            if(appDel.EmailContacts.filter({String($0.emailAddresses.first?.value ?? "").lowercased() == currentTag.lowercased() }).count > 0 )
             {
                let ofArr = appDel.EmailContacts.enumerated().filter({ String($0.element.emailAddresses.first?.value ?? "").lowercased() == currentTag.lowercased() }).map({ $0.offset })
                
                let indx = ofArr[0]
                let tVw = self.tagsView.addTag("\(appDel.EmailContacts[indx].givenName)")
                 tVw.tag = indx + 1
                 tVw.onTap = { tagView in
                      //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                      self.tblContactList.reloadData()
                      //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                      self.tagsView.removeTagView(tagView)
                    
                      let StrEmailId = self.appDel.EmailContacts[tagView.tag - 1].emailAddresses.first?.value as String? ?? ""
                    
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
        
     @IBAction func btnCancelClicked(_ sender: Any)
     {
          self.navigationController?.popViewController(animated: false)
     }
      
     @IBAction func btnDoneClicked(_ sender: Any)
     {
          NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddPhoneCntSelectionDone), object: nil, userInfo: ["Custom":  self.tagsView.tagViews,"OnlyEmailIds":  self.arOnlyEmailIds])
          self.navigationController?.popViewController(animated: false)
     }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.isInSearchMode) ? self.SearchedEmailContacts.count : appDel.EmailContacts.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         return 54
    }
       
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoneContactListingTblCell", for: indexPath) as! PhoneContactListingTblCell
        cell.selectionStyle = .none
        cell.cns_btnSelectWidth.constant = 24
        cell.btnSelection.tag = indexPath.row
        cell.btnSelection.addTarget(self, action: #selector(contactSelectionDone), for: .touchUpInside)
        
        let emailCnt = (self.isInSearchMode) ? self.SearchedEmailContacts[indexPath.row] : appDel.EmailContacts[indexPath.row]
        let CntEmail = emailCnt.emailAddresses.first?.value as String? ?? ""
        
        
        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(CntEmail.lowercased()))
        {
            cell.btnSelection.isSelected = true
        }
        else
        {
            cell.btnSelection.isSelected = false
        }
        
        
        cell.lblTitle.text = emailCnt.givenName
        cell.lblEmail.text = CntEmail
        //cell.lblTitle.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 23)! : UIFont(name: "Helvetica-Bold", size: 18)!)
        return cell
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
           //var actualIndex = indx
           let emailCnt = (self.isInSearchMode) ? self.SearchedEmailContacts[indx] : appDel.EmailContacts[indx]
           let currString = emailCnt.emailAddresses.first?.value as String? ?? ""
//cmtTag            if(self.isInSearchMode)
//           {
//                 let ofArr = appDel.EmailContacts.enumerated().filter({ String($0.element.emailAddresses.first?.value ?? "").lowercased() == currString.lowercased() }).map({ $0.offset })
//                 actualIndex = ofArr[0]
//           }
        
           
        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(currString.lowercased()))
           //if(self.selectedContactIndex.contains(indx))
           //if(self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).count > 0)
           {
//cmtTag               self.tagsView.tagViews.filter({ $0.tag == actualIndex + 1 }).forEach({ self.tagsView.removeTagView($0) })
               //self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).forEach({ self.tagsView.removeTagView($0) })
               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: indx)!)
               //if(self.arOnlyEmailIds.contains(currString))
               //{
                    self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: currString)!)
 
               //}
           }
           else
           {
                       
//cmtTag                let tVw = self.tagsView.addTag(("\(emailCnt.givenName)"))
//cmtTag                tVw.tag = actualIndex + 1
//cmtTag                tVw.onTap = { tagView in
                               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                               //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)

// cmtTag                              let StrEmailId = self.appDel.EmailContacts[tagView.tag - 1].emailAddresses.first?.value as String? ?? ""
//
//                                if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(StrEmailId.lowercased()))
//                               {
//                                    self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
//                               }
//                               self.tagsView.removeTagView(tagView)
//                               self.tblContactList.reloadData()
//
//                               self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
//
//                          }
              self.arOnlyEmailIds.append(currString)
              //self.selectedContactIndex.append(indx)
           }
           //self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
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
            self.SearchedEmailContacts = appDel.EmailContacts.filter({ $0.givenName.lowercased().contains(searchText.lowercased()) })
            self.isInSearchMode = true
            self.tblContactList.reloadData()
        }
        else
        {
            self.SearchedEmailContacts = appDel.EmailContacts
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
