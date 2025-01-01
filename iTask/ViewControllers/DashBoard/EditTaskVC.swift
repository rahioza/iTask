//
//  EditTaskVC.swift
//  iTask
//
//  Created by Intelli on 2020-02-24.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import MobileCoreServices
import Photos
import AVKit

class EditTaskVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UIPickerViewDelegate, UIPickerViewDataSource, UINavigationControllerDelegate {

    @IBOutlet weak var txtProjectName: UITextField!
    @IBOutlet var vw_flags_contanier: UIView!
    @IBOutlet weak var vw_clearBG: UIView!
    @IBOutlet weak var vw_header: UIView!
    @IBOutlet weak var vw_prjSelection: UIView!
    @IBOutlet weak var tblProjectList: UITableView!
    @IBOutlet weak var lblSelectedPrjName: UIButton!
    @IBOutlet weak var lblContactNames: UIButton!
    @IBOutlet var vw_ReptRemndContainer: UIView!
    @IBOutlet var vw_DatePickerContainer: UIView!
    @IBOutlet weak var pck_ScheduleReptRemnd: UIPickerView!
    @IBOutlet var cns_schedule_custom_height: NSLayoutConstraint!
    @IBOutlet var cns_SchRptRmndCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeCancelButtonWithRemove_height: NSLayoutConstraint!
    @IBOutlet var cns_vwPrjCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_vwClorCancelButton_height: NSLayoutConstraint!
    @IBOutlet var dtPicker : UIDatePicker!
    @IBOutlet weak var lblDate: UIButton!
    @IBOutlet weak var lblRepeat: UIButton!
    @IBOutlet weak var lblReminder: UIButton!
    @IBOutlet weak var lblTagsName: UIButton!
    @IBOutlet weak var lblAttachmentCount: UIButton!
    @IBOutlet weak var selectedColorView: UIButton!
    @IBOutlet weak var vw_DateSelWithRemove: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var objTaskDetails : clsProjectTask?
    var ProjectTaskId = 0
    var arProjectsWithChildren : [clsProject] = []
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    let dtpickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 450 : 300)
    let colorpickerWidth : CGFloat = 300 //((UIDevice.current.userInterfaceIdiom == .pad) ? 300 : 300)
    var ScheduleReptRemndSelection = ""
//    var arRepeatOptions : [String] = []
//    var arReminderOptions : [String] = []
    var arOnlyEmailIds : [String] = []
    var SelectedFlag = 1
    var ParentProjectId = 0
    var OnlyDate = ""
    var OnlyTime = ""
    var CustomSelectedText = ""
    var level = 0
    var isCreator = 0
    var isTaskAssignedToMe = 0
    var arMembers : [(String,String)] = []
    var MembersEdited = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        self.CallListProjectsService()
        self.CallViewProjectService()
       // self.dtPicker.minimumDate = Date()
        
        //self.vw_prjSelection.layer.cornerRadius = 20
        self.vw_flags_contanier.layer.cornerRadius = 5
        self.vw_flags_contanier.layer.borderWidth = 1
        self.vw_flags_contanier.layer.borderColor = UIColor.gray.cgColor
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_SchRptRmndCancelButton_height.constant  = 40
            self.cns_SchTimeCancelButton_height.constant  = 40
            self.cns_vwPrjCancelButton_height.constant  = 40
            self.cns_vwClorCancelButton_height.constant = 40
            self.cns_SchTimeCancelButtonWithRemove_height.constant = 40
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(RepeatCustomSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRepeatCustomSelection), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(TagSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectTagSelectionDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ContactSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectCntSelectionDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(RemovedFromTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil)
        
        
        self.txtProjectName.attributedPlaceholder = NSAttributedString(string: "e.g. I-task",
                                                                       attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.addPrjLightGrayColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23) : UIFont(name: "Helvetica", size: 18))!])
        
            
        self.tblProjectList.register(UINib(nibName: "AddTaskProjectsListingTblCell", bundle: nil), forCellReuseIdentifier: "AddTaskProjectsListingTblCell")
        
        // Do any additional setup after loading the view.
    }
    
    @objc func RemovedFromTask(notification : NSNotification)
    {
       //self.isAssignedToMe = 0
        if(self.ProjectTaskId  == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            AppDelegate.sharedDelegate().window?.makeToast("You are removed from the task \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
            self.navigationController?.popToRootViewController(animated: false)
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
           let ChildAr = (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)})
           if(ChildAr!.contains(self.ProjectTaskId))
           {
               AppDelegate.sharedDelegate().window?.makeToast("You are removed from the task \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
              self.navigationController?.popToRootViewController(animated: false)
           }
        }
    }
    
    @objc func ProjectTaskDeleted(notification : NSNotification)
    {
        if(self.ProjectTaskId  == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
           if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemove)
            {
                AppDelegate.sharedDelegate().window?.makeToast("You are removed from the \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
            }
            else if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
            {
                AppDelegate.sharedDelegate().window?.makeToast("The \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\" is deleted.")
            }
            self.navigationController?.popToRootViewController(animated: false)
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != nil && notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
            let ChildAr = (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)})
            if(ChildAr!.contains(self.ProjectTaskId) && notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
            {
                AppDelegate.sharedDelegate().window?.makeToast("The \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\" is deleted.")
                 self.navigationController?.popToRootViewController(animated: false)
            }
        }
    }
    
    func AddChildren(forProject prj: clsProject) {
        self.arProjectsWithChildren.append(prj)
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty  {
                AddChildren(forProject: subprj)
            }
            else
            {
                self.arProjectsWithChildren.append(subprj)
            }
        }
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.ColorCodes.addPrjLightGrayColor {
            textView.text = nil
            textView.textColor = UIColor.ColorCodes.themeBlkColor
            //textView.font = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22) : UIFont(name: "Helvetica", size: 17)
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arProjectsWithChildren.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        
        return 44.0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
          let cell = tableView.dequeueReusableCell(withIdentifier: "AddTaskProjectsListingTblCell", for: indexPath) as! AddTaskProjectsListingTblCell
          cell.selectionStyle = .none
        
          cell.lblTitle.text = self.arProjectsWithChildren[indexPath.row].ProjectName
          cell.vwProjectIcon.backgroundColor = UIColor(hex: self.arProjectsWithChildren[indexPath.row].ProjectColor)
        
          if(self.arProjectsWithChildren[indexPath.row].ProjectLevel == 1)
          {
                cell.cns_prjIcon_left.constant = 20
                cell.cns_prjTitle_left.constant = 20
          }
          else
          {
                if(self.arProjectsWithChildren[indexPath.row].ProjectLevel == 2)
                {
                    cell.cns_prjIcon_left.constant = 50
                }
                else
                {
                    cell.cns_prjIcon_left.constant = CGFloat(50 + (10 * (self.arProjectsWithChildren[indexPath.row].ProjectLevel - 2)) + (15 * (self.arProjectsWithChildren[indexPath.row].ProjectLevel - 2)))
                }
                cell.cns_prjTitle_left.constant = 15
          }
          return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        self.vw_prjSelection.removeFromSuperview()
        self.vw_header.isUserInteractionEnabled = true
        self.vw_clearBG.isHidden = true
        self.ParentProjectId = self.arProjectsWithChildren[indexPath.row].ProjectId
        self.arMembers.removeAll()
        self.objTaskDetails?.ImmediateParentId! = self.ParentProjectId
        self.CallListProjectMembersService()
        self.arOnlyEmailIds = []
        self.lblContactNames.setTitle("No Member", for: .normal)
        self.lblContactNames.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        self.lblSelectedPrjName.setTitle(self.arProjectsWithChildren[indexPath.row].ProjectName, for: .normal)
        self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
    }
    
    override func viewWillAppear(_ animated: Bool) {
         IQKeyboardManager.shared.previousNextDisplayMode = .alwaysHide
    }
    
    override func viewWillDisappear(_ animated: Bool) {
         IQKeyboardManager.shared.previousNextDisplayMode = .alwaysShow
    }
    
    @IBAction func btnCancelClicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnDoneClicked(_ sender: Any)
    {
        if(self.txtProjectName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            self.showMessageAlert(message: "Please enter Project Name.")
        }
        else
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallEditTaskService()
        }
    }
    
    func CallEditTaskService()
    {
        self.view.endEditing(true)
            
        var params : [String : Any] = [AddProjectKeys.keyTaskId : self.ProjectTaskId, AddProjectKeys.keyProjectName : self.txtProjectName.text!, AddProjectKeys.keyProjectFlag : "\(self.SelectedFlag)", AddProjectKeys.keyProjectParentId : "\(self.ParentProjectId)", AddProjectKeys.keyProjectDueDate : self.OnlyDate, AddProjectKeys.keyProjectDueDateTime : self.OnlyTime, AddProjectKeys.keyProjectReminder : self.lblReminder.title(for: .normal)!, AddProjectKeys.keyProjectRepeat : self.lblRepeat.title(for: .normal)!]
        
        if(self.lblTagsName.title(for: .normal) != "No Tag")
        {
            params[AddProjectKeys.keyProjectTagNames] = self.lblTagsName.title(for: .normal)!
        }
        if(self.lblContactNames.title(for: .normal) != "No Member")
        {
            params[AddProjectKeys.keyProjectContactEmailIds] = Array(Set(self.arOnlyEmailIds)).joined(separator: ",")
        }
            
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_task_api, parameters: params) { (response) in
        
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
           
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    AppDelegate.sharedDelegate().window?.makeToast("Task Edited Successfully.")
                    
                    var dict : [String : Any] = [:]
                    dict[TasksSubProjectsListKeys.OriginalDueDate] = response.result[TasksSubProjectsListKeys.OriginalDueDate].stringValue
                    dict[TasksSubProjectsListKeys.OriginalDueDateTime] = response.result[TasksSubProjectsListKeys.OriginalDueDateTime].stringValue
                    dict[PushNotificationKeysConstant.keyParentId] = self.objTaskDetails?.ParentId
                                       
                    self.objTaskDetails?.ProjectTaskId = self.ProjectTaskId
                    self.objTaskDetails?.ProjectTaskName = self.txtProjectName.text!
                    self.objTaskDetails?.Flag = self.SelectedFlag
                    self.objTaskDetails?.Repeat = self.lblRepeat.title(for: .normal)!
                    if(self.lblTagsName.title(for: .normal) != "No Tag")
                    {
                        self.objTaskDetails?.TagsName = self.lblTagsName.title(for: .normal)!
                    }
                    else
                    {
                        self.objTaskDetails?.TagsName = ""
                    }
                    self.objTaskDetails?.Reminder = self.lblReminder.title(for: .normal)!
                    self.objTaskDetails?.DueDate = response.result[TasksSubProjectsListKeys.DueDate].stringValue
                    self.objTaskDetails?.ParentId = self.ParentProjectId
                    if(self.ParentProjectId != 0 && self.arProjectsWithChildren.map({ $0.ProjectId }).contains(self.ParentProjectId))
                    {
                        let idx_Arr = self.arProjectsWithChildren.enumerated().filter({ $0.element.ProjectId == self.ParentProjectId }).map({ $0.offset })
                        if(idx_Arr.count > 0)
                        {
                            self.objTaskDetails?.ParentProjectName = self.arProjectsWithChildren[idx_Arr[0]].ProjectName
                            self.objTaskDetails?.Color = self.arProjectsWithChildren[idx_Arr[0]].ProjectColor
                        }
                    }
                    else
                    {
                        self.objTaskDetails?.ParentProjectName = ""
                        self.objTaskDetails?.Color = ""
                    }
                    
                    dict[PushNotificationKeysConstant.keyTaskDetails] = self.objTaskDetails
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskDetailsEdited), object: nil, userInfo: dict)
                    
                    if(self.MembersEdited == true)
                    {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTaskMembersDone), object: nil, userInfo: [PushNotificationKeysConstant.keyTaskId:  self.ProjectTaskId, "MemberEmails":  response.result[TasksSubProjectsListKeys.MemberEmails].stringValue, "MemberNames":  response.result[TasksSubProjectsListKeys.MemberNames].stringValue])
                    }
                    
                    if(dict[PushNotificationKeysConstant.keyParentId] as? Int != self.ParentProjectId)
                    {
//                        var dict1 : [AnyHashable : Any] = [:]
//                        dict1["Decrement"] = 1
//                        dict1[PushNotificationKeysConstant.keyParentId] =  dict[PushNotificationKeysConstant.keyParentId] as? Int
//                        dict1["Increment"] = 1
//                        dict1[PushNotificationKeysConstant.keyId] =  self.ParentProjectId
//                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict1)
                    }
                    
                    if(response.result[MainResponseCodeConstant.keyTagsList].arrayValue.count > 0)
                    {
                        AppDelegate.sharedDelegate().arTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                        AppDelegate.sharedDelegate().arDashboardTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                    }
                    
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

    @IBAction func btnProjectSelectionClicked(_ sender: Any)
    {
        self.view.endEditing(true)
//        let stX : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 80.0 : 30.0
//        let hgt : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 240.0 : 340.0
//           self.vw_prjSelection.frame = CGRect(x: stX, y:  ((UIScreen.main.bounds.size.height - hgt)/2), width: (UIScreen.main.bounds.size.width - (stX * 2)), height: hgt)
        let wd = UIScreen.main.bounds.size.width
        self.vw_prjSelection.frame = CGRect(x: (wd - dtpickerWidth)/2, y: ((UIScreen.main.bounds.size.height - self.vw_prjSelection.frame.size.height)/2), width: dtpickerWidth, height: self.vw_prjSelection.frame.size.height)
        self.view.addSubview(self.vw_prjSelection)
        self.vw_header.isUserInteractionEnabled = false
        self.vw_clearBG.isHidden = false
    }
    
    @IBAction func btnFlagClicked(_ sender: Any)
    {
        for btnFlag in self.vw_flags_contanier.subviews
        {
            btnFlag.backgroundColor = .clear
        }
        
        let btnCurrent = sender as! UIButton
        btnCurrent.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
        self.SelectedFlag = btnCurrent.tag
    }
       
    
    @IBAction func btnScheduleDateClicked(_ sender: Any)
    {
        self.AddSchOptionsView(viewTobeAdded: self.vw_DatePickerContainer)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd MMM yyyy hh:mm a"
        dateFormatter.locale = self.dtPicker.locale
        //"dd MMM YYYY hh:mm a"
        // HH:mm:ss z
        if(self.lblDate.title(for: .normal) != "No Date")
        {
            let date = dateFormatter.date(from: self.lblDate.title(for: .normal)!)
            dateFormatter.dateFormat =  "yyyy-MM-dd hh:mm a"
            let yourDate = dateFormatter.string(from: date!)
           
            print(yourDate)
            self.dtPicker.date = dateFormatter.date(from: yourDate)!
            self.vw_DateSelWithRemove.isHidden = false
        }
        else
        {
            self.vw_DateSelWithRemove.isHidden = true
            self.dtPicker.date = Date()
        }
    }
    
    @IBAction func btnScheduleRemndClicked(_ sender: Any)
    {
        if(self.lblDate.title(for: .normal) == "No Date")
        {
            self.showMessageAlert(message: "Please select Date first to set Reminders.")
            return
        }
        self.cns_schedule_custom_height.constant = 0
        self.ScheduleReptRemndSelection = "Reminder"
        self.AddSchOptionsView(viewTobeAdded: self.vw_ReptRemndContainer)
        self.pck_ScheduleReptRemnd.reloadComponent(0)
        self.pck_ScheduleReptRemnd.selectRow(AppDelegate.sharedDelegate().arReminderOptions.firstIndex(of: self.lblReminder.title(for: .normal)!)!, inComponent: 0, animated: false)
    }
    
    @IBAction func btnScheduleReptClicked(_ sender: Any)
    {
        if(self.lblDate.title(for: .normal) == "No Date")
        {
            self.showMessageAlert(message: "Please select Date first to set Repeat.")
            return
        }
        self.cns_schedule_custom_height.constant = self.cns_SchTimeCancelButton_height.constant - 1
        self.ScheduleReptRemndSelection = "Repeat"
        self.AddSchOptionsView(viewTobeAdded: self.vw_ReptRemndContainer)
        self.pck_ScheduleReptRemnd.reloadComponent(0)
        if(AppDelegate.sharedDelegate().arRepeatOptions.firstIndex(of: self.lblRepeat.title(for: .normal)!) != nil)
        {
            self.pck_ScheduleReptRemnd.selectRow(AppDelegate.sharedDelegate().arRepeatOptions.firstIndex(of: self.lblRepeat.title(for: .normal)!)!, inComponent: 0, animated: false)
        }
        else
        {
            self.pck_ScheduleReptRemnd.selectRow(0, inComponent: 0, animated: false)
        }
    }
    
    @objc func RepeatCustomSelected(notification : NSNotification)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_ReptRemndContainer.removeFromSuperview()
        self.CustomSelectedText = "Every \(notification.userInfo!["Custom"] as! String)"
        self.lblRepeat.setTitle(self.CustomSelectedText, for: .normal)
        self.lblRepeat.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
    }
    
    @objc func TagSelected(notification : NSNotification)
    {
        let arTags = notification.userInfo!["Custom"] as! [TagView]
        let TArray = arTags.map({ $0.title(for: .normal) }) as! [String]
        if(TArray.count > 0)
        {
            self.lblTagsName.setTitle(TArray.joined(separator: ","), for: .normal)
            self.lblTagsName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        else
        {
            self.lblTagsName.setTitle("No Tag", for: .normal)
            self.lblTagsName.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        }
//        if(self.lblTagsName.title(for: .normal) != nil)
//        {
//            self.lblTagsName.isHidden = false
//        }
    }
    
    @objc func ContactSelected(notification : NSNotification)
    {
        self.MembersEdited = true
        let arTags = notification.userInfo!["Custom"] as! [TagView]
        let TArray = arTags.map({ $0.title(for: .normal) }) as! [String]
        if(TArray.count > 0)
        {
            self.lblContactNames.setTitle(TArray.joined(separator: ","), for: .normal)
            self.lblContactNames.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        else
        {
            self.lblContactNames.setTitle("No Member", for: .normal)
            self.lblContactNames.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        }
//        if(self.lblContactNames.title(for: .normal) != nil)
//        {
//             self.lblContactNames.isHidden = false
//        }
        self.arOnlyEmailIds = notification.userInfo!["OnlyEmailIds"] as! [String]
    }
        
    @IBAction func btnRepeatCustomClicked(_ sender: Any)
    {
        let RepeatCustomVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "RepeatCustomVC") as! RepeatCustomVC
        RepeatCustomVC.selectedCustomText = self.CustomSelectedText
        self.navigationController?.pushViewController(RepeatCustomVC, animated: false)
    }
    
   @IBAction func btnContactSelectionClicked(_ sender: Any)
   {
        var AllowedToView = false
        if(self.isCreator == 0)
        {
           if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
           {
               self.showMessageAlert(message: "You are not allowed to edit members.")
           }
           else if(self.isTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyTaskMembers)
           {
               self.showMessageAlert(message: "You are not allowed to edit members.")
           }
           else
           {
               AllowedToView = true
           }
       }
       else
       {
           AllowedToView = true
       }
    
       if(AllowedToView == true && self.arMembers.count > 0)
       {
           let memberListVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "MembersForEditTaskVC") as! MembersForEditTaskVC
           memberListVC.arOnlyEmailIds = self.arOnlyEmailIds
           if(self.lblContactNames.title(for: .normal) != "No Member")
           {
                memberListVC.arCurrentTags = self.lblContactNames.title(for: .normal)!.split(separator: ",").map(String.init)
           }
           memberListVC.arContacts = self.arMembers
           self.navigationController?.pushViewController(memberListVC, animated: false)
       }
   }
    
    @IBAction func btnTagSelectionClicked(_ sender: Any)
    {
        let TagSelectionVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TagSelectionVC") as! TagSelectionVC
        if(self.lblTagsName.title(for: .normal) != "No Tag")
        {
            TagSelectionVC.arCurrentTags = self.lblTagsName.title(for: .normal)!.split(separator: ",").map(String.init)
        }
        TagSelectionVC.CalledFrom = "Edit"
        self.navigationController?.pushViewController(TagSelectionVC, animated: false)
    }
    
    func AddSchOptionsView(viewTobeAdded : UIView)
    {
        self.view.endEditing(true)
        self.vw_clearBG.isHidden = false
        self.vw_header.isUserInteractionEnabled = false
        let wd = UIScreen.main.bounds.size.width
        if(viewTobeAdded == self.vw_DatePickerContainer)
        {
            viewTobeAdded.frame = CGRect(x: (wd - dtpickerWidth)/2, y: ((UIScreen.main.bounds.size.height - viewTobeAdded.frame.size.height)/2), width: dtpickerWidth, height: viewTobeAdded.frame.size.height)
        }
        else
        {
            viewTobeAdded.frame = CGRect(x: (wd - pickerWidth)/2, y: ((UIScreen.main.bounds.size.height - viewTobeAdded.frame.size.height)/2), width: pickerWidth, height: viewTobeAdded.frame.size.height)
        }
        self.view.addSubview(viewTobeAdded)
    }
    
    @IBAction func btnCancelSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_ReptRemndContainer.removeFromSuperview()
    }
    
    @IBAction func btnAddSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_ReptRemndContainer.removeFromSuperview()
        
        let idx = self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)
        if(self.ScheduleReptRemndSelection == "Reminder")
        {
             self.lblReminder.setTitle(AppDelegate.sharedDelegate().arReminderOptions[idx], for: .normal)
             if(idx == 0)
             {
                self.lblReminder.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
             }
             else
             {
                 self.lblReminder.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
             }
        }
        else
        {
                self.lblRepeat.setTitle(AppDelegate.sharedDelegate().arRepeatOptions[idx], for: .normal)
                if(idx == 0)
                {
                    self.lblRepeat.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
                }
                else
                {
                    self.lblRepeat.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                }
                self.CustomSelectedText = ""
        }
    }
    
    @IBAction func btnCancelDateClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_DatePickerContainer.removeFromSuperview()
    }
    
    @IBAction func btnRemoveDateClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_DatePickerContainer.removeFromSuperview()
        self.lblDate.setTitle("No Date", for: .normal)
        self.lblDate.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        self.OnlyDate = ""
        self.OnlyTime = ""
        
        self.lblReminder.setTitle(AppDelegate.sharedDelegate().arReminderOptions[0], for: .normal)
        self.lblRepeat.setTitle(AppDelegate.sharedDelegate().arRepeatOptions[0], for: .normal)
        self.lblReminder.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        self.lblRepeat.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        self.CustomSelectedText = ""
    }
        
    @IBAction func btnAddDateClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_DatePickerContainer.removeFromSuperview()
        
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd hh:mm a"
        
        let myString = formatter.string(from: self.dtPicker.date)
        let yourDate = formatter.date(from: myString)
        formatter.dateFormat = "dd MMM YYYY hh:mm a"
        let selectedDate = formatter.string(from: yourDate!)
        self.lblDate.setTitle(selectedDate, for: .normal)
        self.lblDate.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        
        formatter.dateFormat = "dd MMM YYYY"
        self.OnlyDate = formatter.string(from: yourDate!)
        formatter.dateFormat = "HH:mm"
        self.OnlyTime = formatter.string(from: yourDate!)
    }
    
    @IBAction func btnCancelPrjSelectionClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_prjSelection.removeFromSuperview()
    }
    
    @IBAction func btnNoParentClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_prjSelection.removeFromSuperview()
        self.lblSelectedPrjName.setTitle("No Parent", for: .normal)
        self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        self.ParentProjectId = 0
        self.arMembers.removeAll()
        self.arOnlyEmailIds = []
        self.lblContactNames.setTitle("No Member", for: .normal)
        self.lblContactNames.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
            
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int
    {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int
    {
        if(self.ScheduleReptRemndSelection == "Repeat")
        {
            return AppDelegate.sharedDelegate().arRepeatOptions.count
        }
        else
        {
            return AppDelegate.sharedDelegate().arReminderOptions.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView
    {
        var pickerLabel: UILabel? = (view as? UILabel)
        if pickerLabel == nil {
            pickerLabel = UILabel()
            pickerLabel?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23)! : UIFont(name: "Helvetica", size: 18)!)
            pickerLabel?.textAlignment = .center
        }
        if(self.ScheduleReptRemndSelection == "Repeat")
        {
            pickerLabel?.text = AppDelegate.sharedDelegate().arRepeatOptions[row]
        }
        else
        {
            pickerLabel?.text = AppDelegate.sharedDelegate().arReminderOptions[row]
        }
        pickerLabel?.textColor = UIColor.ColorCodes.themeBlkColor

        return pickerLabel!
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat
    {
        return (UIDevice.current.userInterfaceIdiom == .pad) ? 44.0 : 30.0
    }
    
    
    func CallListProjectsService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_projects_api, parameters: [ProjectListKey.keyType : "task"]) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    let arProjects = response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsProject.init)
                    
                    for prj in arProjects
                    {
                        self.AddChildren(forProject: prj)
                    }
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
        }
    }
        
    func CallViewProjectService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.view_project_task_api, parameters: [ViewProjectTaskKey.keyProjectTaskId : self.ProjectTaskId]) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
     
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    self.objTaskDetails = clsProjectTask(fromJson: response.result[MainResponseCodeConstant.keyProjectTaskDetails])
                    self.setProjectData()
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
    
    func setProjectData()
    {
        self.txtProjectName.text = self.objTaskDetails?.ProjectTaskName
               
        let btnFlag  = self.vw_flags_contanier.viewWithTag((self.objTaskDetails?.Flag!)!)
        btnFlag!.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
        self.SelectedFlag = btnFlag!.tag
                
        if((self.objTaskDetails?.ParentProjectName.count)! > 0)
        {
            self.ParentProjectId = (self.objTaskDetails?.ParentId!)!
            self.lblSelectedPrjName.setTitle(self.objTaskDetails?.ParentProjectName, for: .normal)
            self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
            self.CallListProjectMembersService()
        }
        
        if((self.objTaskDetails?.Reminder.count)! > 0)
        {
             self.lblReminder.setTitle(self.objTaskDetails?.Reminder, for: .normal)
             let idx = AppDelegate.sharedDelegate().arReminderOptions.firstIndex(of: self.objTaskDetails!.Reminder)
             if(idx == 0)
             {
                self.lblReminder.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
             }
             else
             {
                 self.lblReminder.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
             }
        }
       
        if((self.objTaskDetails?.Repeat.count)! > 0)
        {
             self.lblRepeat.setTitle(self.objTaskDetails?.Repeat, for: .normal)
             if(AppDelegate.sharedDelegate().arRepeatOptions.contains(self.objTaskDetails!.Repeat))
             {
                let idx = AppDelegate.sharedDelegate().arRepeatOptions.firstIndex(of: self.objTaskDetails!.Repeat)
                if(idx == 0)
                {
                    self.lblRepeat.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
                }
                else
                {
                    self.lblRepeat.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                }
            }
            else
            {
                self.CustomSelectedText = self.objTaskDetails!.Repeat
                self.lblRepeat.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
            }
        }
        
        if((self.objTaskDetails?.TagsName.count)! > 0)
        {
            self.lblTagsName.setTitle(self.objTaskDetails?.TagsName, for: .normal)
            self.lblTagsName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
               
        if((self.objTaskDetails?.DueDate.count)! > 0)
        {
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            var date = formatter.date(from:"\((self.objTaskDetails?.DueDate)!)")
            if((self.objTaskDetails?.DueDateTime)!.count > 0)
            {
                formatter.dateFormat = "yyyy-MM-dd HH:mm"
                date = formatter.date(from:"\((self.objTaskDetails?.DueDate)!) \((self.objTaskDetails?.DueDateTime)!)")
            }
            
            formatter.dateFormat = "dd MMM yyyy hh:mm a"
            let selectedDate = formatter.string(from: date!)
            self.lblDate.setTitle(selectedDate, for: .normal)
            self.lblDate.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
            
            formatter.dateFormat = "dd MMM YYYY"
            self.OnlyDate = formatter.string(from: date!)
            formatter.dateFormat = "HH:mm"
            self.OnlyTime = formatter.string(from: date!)
        }
        
        if(((self.objTaskDetails?.Members.count)!) > 0)
        {
            self.arOnlyEmailIds = (self.objTaskDetails?.Members!.split(separator: ",").map(String.init))!
//            var currentTags : [String] = []
//            for email in self.arOnlyEmailIds
//            {
//                let ofArr = AppDelegate.sharedDelegate().EmailContacts.enumerated().filter({ String($0.element.emailAddresses.first?.value ?? "").lowercased() == email.lowercased() }).map({ $0.offset })
//                if(ofArr.count > 0)
//                {
//                    currentTags.append(AppDelegate.sharedDelegate().EmailContacts[ofArr[0]].givenName)
//                }
//                else
//                {
//                    currentTags.append(String(email))
//                }
//            }
            
            self.lblContactNames.setTitle(self.objTaskDetails?.MemberNames, for: .normal)
                //currentTags.joined(separator: ","), for: .normal)
            self.lblContactNames.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        
    }
    
    func CallListProjectMembersService()
    {
       // self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_project_members_api, parameters: [GetMembersListParam.keyProjectTaskId : self.objTaskDetails?.ImmediateParentId! as Any]) { (response) in
            //self.ParentProjectId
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
                        self.arMembers.append((member[ListMembersKeys.keyMemberName].stringValue,member[ListMembersKeys.keyMemberEmail].stringValue))
                    }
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
        }
    }
    
}
