//
//  MembersForEditTaskVC.swift
//  iTask
//
//  Created by Intelli on 2020-02-28.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class MembersForEditTaskVC: UIViewController, UITableViewDelegate, UITableViewDataSource, TagListViewDelegate, UISearchBarDelegate {
    
    @IBOutlet weak var tblContactList: UITableView!
    @IBOutlet var vw_Header: UIView!
    @IBOutlet var vw_clearBG: UIView!
    @IBOutlet var cns_TagView_height: NSLayoutConstraint!
    @IBOutlet var tagsView: TagListView!
    @IBOutlet var scrBar: UISearchBar!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!

    var arContacts : [(String, String)] = []
    //var selectedContactIndex : [Int] = []
    var arCurrentTags : [String] = []
    var arOnlyEmailIds : [String] = []
    var arSearchedContacts : [(String, String)] = []
    var isInSearchMode = false
    var calledFrom = "Edit"
    var PrjId : Int = 0
    var TaskId : Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblContactList.register(UINib(nibName: "ContactListingTblCell", bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
        
        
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
        
        if(self.calledFrom == "Edit")
        {
            self.setExistingTags()
        }
        else
        {
             self.CallListProjectMembersService()
        }
             // Do any additional setup after loading the view.
    }
        
     func setExistingTags()
     {
         for currentTag in arCurrentTags
         {
            if(self.arContacts.filter({ $0.0.lowercased() == currentTag.lowercased() }).count > 0 )
             {
                let ofArr = self.arContacts.enumerated().filter({ $0.element.0.lowercased() == currentTag.lowercased() }).map({ $0.offset })
                
                let indx = ofArr[0]
                let tVw = self.tagsView.addTag("\(self.arContacts[indx].0)")
                 tVw.tag = indx + 1
                 tVw.onTap = { tagView in
                      //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                      self.tblContactList.reloadData()
                      //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)
                      self.tagsView.removeTagView(tagView)
                    
                      let StrEmailId = self.arContacts[tagView.tag - 1].1
                    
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
       }
       
       override func viewWillDisappear(_ animated: Bool) {
           super.viewWillDisappear(animated)
       }
    
     @IBAction func btnCancelClicked(_ sender: Any)
     {
          self.navigationController?.popViewController(animated: false)
     }
      
     @IBAction func btnDoneClicked(_ sender: Any)
     {
        if(self.calledFrom == "Edit")
        {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectCntSelectionDone), object: nil, userInfo: ["Custom":  self.tagsView.tagViews,"OnlyEmailIds":  self.arOnlyEmailIds])
            self.navigationController?.popViewController(animated: false)
        }
        else
        {
            self.CallEditTaskMembersService()
        }
        
     }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.isInSearchMode) ? self.arSearchedContacts.count : self.arContacts.count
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
        
        let emailCnt = (self.isInSearchMode) ? self.arSearchedContacts[indexPath.row] : self.arContacts[indexPath.row]
        let CntEmail = emailCnt.1
        
        
        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(CntEmail.lowercased()))
        {
            cell.btnSelection.isSelected = true
        }
        else
        {
            cell.btnSelection.isSelected = false
        }
        
        
        cell.lblTitle.text = emailCnt.0
        cell.lblTitle.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 23)! : UIFont(name: "Helvetica-Bold", size: 18)!)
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
           var actualIndex = indx
           let emailCnt = (self.isInSearchMode) ? self.arSearchedContacts[indx] : self.arContacts[indx]
           let currString = emailCnt.1
           if(self.isInSearchMode)
           {
                 let ofArr = self.arContacts.enumerated().filter({ $0.element.1.lowercased() == currString.lowercased() }).map({ $0.offset })
                 actualIndex = ofArr[0]
           }
        
           
        if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(currString.lowercased()))
           //if(self.selectedContactIndex.contains(indx))
           //if(self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).count > 0)
           {
               self.tagsView.tagViews.filter({ $0.tag == actualIndex + 1 }).forEach({ self.tagsView.removeTagView($0) })
               //self.tagsView.tagViews.filter({ $0.title(for: .normal) == "\(appDel.EmailContacts[indx].givenName) - \(currString)" }).forEach({ self.tagsView.removeTagView($0) })
               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: indx)!)
               //if(self.arOnlyEmailIds.contains(currString))
               //{
                    self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: currString)!)
 
               //}
           }
           else
           {
                       
              let tVw = self.tagsView.addTag(("\(emailCnt.0)"))
              tVw.tag = actualIndex + 1
              tVw.onTap = { tagView in
                               //self.selectedContactIndex.remove(at: self.selectedContactIndex.firstIndex(of: tagView.tag - 1)!)
                               //self.tblContactList.reloadRows(at: [IndexPath(row: tagView.tag - 1, section: 0)], with: .none)

                               let StrEmailId = self.arContacts[tagView.tag - 1].1
                
                                if(self.arOnlyEmailIds.map({ $0.lowercased() }).contains(StrEmailId.lowercased()))
                               {
                                    self.arOnlyEmailIds.remove(at: self.arOnlyEmailIds.firstIndex(of: StrEmailId)!)
                               }
                               self.tagsView.removeTagView(tagView)
                               self.tblContactList.reloadData()
                
                               self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
                
                          }
              self.arOnlyEmailIds.append(currString)
              //self.selectedContactIndex.append(indx)
           }
           self.cns_TagView_height.constant = self.tagsView.intrinsicContentSize.height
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
            self.arSearchedContacts = self.arContacts.filter({ $0.0.lowercased().contains(searchText.lowercased()) })
            self.isInSearchMode = true
            self.tblContactList.reloadData()
        }
        else
        {
            self.arSearchedContacts = self.arContacts
            self.tblContactList.reloadData()
        }
//        else
//        {
//           self.isInSearchMode = false
//           self.scrBar.resignFirstResponder()
//           self.tblContactList.reloadData()
//        }
    }
    
    func CallListProjectMembersService()
    {
       // self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_project_members_api, parameters: [GetMembersListParam.keyProjectTaskId : self.PrjId]) { (response) in
           
          //  self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    let arMembers = response.result[MainResponseCodeConstant.keyMembersList].arrayValue
                    for member in arMembers
                    {
                        self.arContacts.append((member[ListMembersKeys.keyMemberName].stringValue,member[ListMembersKeys.keyMemberEmail].stringValue))
                    }
                    if(arMembers.count == 0)
                    {
                        self.showMessageAlert(message: "No other member found.")
                    }
                    
                    self.tblContactList.reloadData()
                    self.setExistingTags()
                }
                else
                {
                    self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                self.showMessageAlert(message: response.error!.localizedDescription)
               // self.lblErrorMessage.text = response.error!.localizedDescription
            }
        }
    }
    
    func CallEditTaskMembersService()
    {
        var emails = ""
        if(self.arOnlyEmailIds.count > 1)
        {
            emails = self.arOnlyEmailIds.joined(separator: ",")
        }
        else if(self.arOnlyEmailIds.count == 1)
        {
            emails = self.arOnlyEmailIds[0]
        }
        
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.edit_task_members_api, parameters: [EditTaskMemberParam.keyTaskId : self.TaskId, EditTaskMemberParam.keyMembers : emails]) { (response) in
           
          //  self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTaskMembersDone), object: nil, userInfo: [PushNotificationKeysConstant.keyTaskId:  self.TaskId, "MemberEmails":  response.result[TasksSubProjectsListKeys.MemberEmails].stringValue, "MemberNames":  response.result[TasksSubProjectsListKeys.MemberNames].stringValue])
                    self.navigationController?.popViewController(animated: false)
                }
                else
                {
                    self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                }
            }
            else
            {
                self.showMessageAlert(message: response.error!.localizedDescription)
               // self.lblErrorMessage.text = response.error!.localizedDescription
            }
        }
    }
    
}
