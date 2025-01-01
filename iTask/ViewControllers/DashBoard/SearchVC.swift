//
//  SearchVC.swift
//  iTask
//
//  Created by Intelli on 2020-04-23.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import SDWebImage
//import AVFoundation
//import MobileCoreServices
import AVKit

class SearchVC : UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate, UIPickerViewDelegate, UIPickerViewDataSource
{
    
    @IBOutlet weak var tblTasks: UITableView!
    @IBOutlet weak var vw_Title: UIView!
    @IBOutlet weak var scrBar: UISearchBar!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_clearBG: UIView!
    @IBOutlet var vw_ReptRemndContainer: UIView!
    @IBOutlet var vw_DatePickerContainer: UIView!
    @IBOutlet weak var pck_ScheduleReptRemnd: UIPickerView!
    @IBOutlet var cns_schedule_custom_height: NSLayoutConstraint!
    @IBOutlet var cns_SchRptRmndCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeCancelButtonWithRemove_height: NSLayoutConstraint!
    @IBOutlet var dtPicker : UIDatePicker!
    @IBOutlet weak var vw_DateSelWithRemove: UIView!
    @IBOutlet var cns_vw_header_height: NSLayoutConstraint!
    @IBOutlet var stck_container: UIStackView!
    
    var arTasks : [clsTasks_SubProjectsList] = []
//    var PrjId =  0
//    var PrjName =  ""
//    var SearchedTasks : [clsTasks_SubProjectsList] = []
//    var isInSearchMode = false
//    var ListFor = "Inbox"
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    let dtpickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 450 : 300)
    //var arReminderOptions : [String] = []
    var OnlyDate = ""
    var OnlyTime = ""
    var TaskIndexForOperations = 0
    var level = 0
    var isCreator = 0
    var SelectedIndex = 0
    var isCurrentProjectDeletion = false
    var status = 1
    var SelectedType = SearchType.keyTask
    var arComments: [clsComment] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //self.dtPicker.minimumDate = Date()
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
              self.cns_SchRptRmndCancelButton_height.constant  = 40
              self.cns_SchTimeCancelButton_height.constant  = 40
              self.cns_SchTimeCancelButtonWithRemove_height.constant = 40
              self.cns_vw_header_height.constant = 56
        }
        
//        self.tblTasks.rowHeight = UITableView.automaticDimension
//        self.tblTasks.estimatedRowHeight = 126

        //self.CallInboxListService()
       
        self.tblTasks.register(UINib(nibName: "TasksListTblCell", bundle: nil), forCellReuseIdentifier: "TasksListTblCell")
        self.tblTasks.register(UINib(nibName: "TasksPageProjectsListTblCell", bundle: nil), forCellReuseIdentifier: "TasksPageProjectsListTblCell")
        self.tblTasks.register(UINib(nibName: "ContactListingTblCell", bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
        self.tblTasks.register(UINib(nibName: "CommentListTblCell", bundle: nil), forCellReuseIdentifier: "CommentListTblCell")
        
        NotificationCenter.default.addObserver(self, selector: #selector(DocumentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(CommentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectNameEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectNameEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(RemovedFromTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(AssignedTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAssignedTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskCompleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCompleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskUnCompleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskUnCompleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectStatusChanged), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(EditTaskMembersDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTaskMembersDone), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(EditTagsDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTagsDone), object: nil)
         NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDetailsEdited), object: nil)
        
        // Do any additional setup after loading the view.
    }
    
    @objc func ProjectTaskDetailsEdited(notification : NSNotification)
    {
           if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
           {
                   self.CallToSearchService()
           }
    }
    
    @objc func EditTaskMembersDone(notification : NSNotification)
    {
       let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
       if(matchedIndx.count > 0)
       {
            self.arTasks[matchedIndx[0]].MemberNames = (notification.userInfo!["MemberNames"] as? String)
            self.arTasks[matchedIndx[0]].MemberEmails = (notification.userInfo!["MemberEmails"] as? String)
            self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
       }
    }
    
    @objc func ProjectStatusChanged(notification : NSNotification)
    {
        let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
        if(matchedIndx.count > 0)
        {
            self.arTasks[matchedIndx[0]].ProjectTaskStatus = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int)
            if(notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int == 3)
            {
                self.arTasks[matchedIndx[0]].IsOverdue = 0
            }
            self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
        }
    }
    
    @objc func TaskUnCompleted(notification : NSNotification)
    {
       let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
       if(matchedIndx.count > 0)
       {
           self.arTasks[matchedIndx[0]].ProjectTaskStatus = 1
           self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
       }
       
    }
    
    @objc func TaskCompleted(notification : NSNotification)
    {
        let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
        if(matchedIndx.count > 0)
        {
            if(notification.userInfo![PushNotificationKeysConstant.keyIsRepeated] as? Int == 0)
            {
                self.arTasks[matchedIndx[0]].ProjectTaskStatus = 3
                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
            }
            
        }
    }
    
    @objc func AssignedTask(notification : NSNotification)
    {
        let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
        if(matchedIndx.count > 0)
        {
            self.arTasks[matchedIndx[0]].IsTaskAssignedToMe = 1
            self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
        }
    }
    
    @objc func RemovedFromTask(notification : NSNotification)
    {
//       let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
//       if(matchedIndx.count > 0)
//       {
//           self.arTasks[matchedIndx[0]].IsTaskAssignedToMe = 0
//           self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
//       }
        
//       if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
//       {
//           let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
//           self.arTasks.remove(at: idx!)
//           self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//       }
        
        var ChildAr : [Int] = []
        ChildAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
              ChildAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
              
        for chId in ChildAr
        {
            if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
            {
                let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: chId)
                self.arTasks.remove(at: idx!)
                self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
            }
        }
        
    }
    
    @objc func DocumentCountUpdated(notification : NSNotification)
    {
        let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
        if(matchedIndx.count > 0)
        {
            self.arTasks[matchedIndx[0]].DocumentCount = notification.userInfo![PushNotificationKeysConstant.keyAttachmentCount] as? Int
            self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
        }
    }
    
    @objc func CommentCountUpdated(notification : NSNotification)
    {
        let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
    
        if(matchedIndx.count > 0)
        {
            if(notification.userInfo!["Add1Comment"] != nil)
            {
                self.arTasks[matchedIndx[0]].CommentCount = self.arTasks[matchedIndx[0]].CommentCount + 1
                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
            }
            else
            {
                self.arTasks[matchedIndx[0]].CommentCount = notification.userInfo![PushNotificationKeysConstant.keyCmtCount] as? Int
                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
            }
        }
    }
    
    @objc func ProjectTaskDeleted(notification : NSNotification)
    {
        var ChildAr : [Int] = []
        ChildAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != nil && notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String != "")
        {
            ChildAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllChildIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
                
        for chId in ChildAr
        {
             if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
             {
                let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: chId)
                self.arTasks.remove(at: idx!)
                self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
             }
        }
    }
    
    @objc func ProjectNameEdited(notification : NSNotification)
    {
        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
        {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
            self.arTasks[idx!].ProjectTaskName = (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)
            self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
        }
    }
    
    @objc func EditTagsDone(notification : NSNotification)
    {
        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
        {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
            self.arTasks[idx!].TagsName = (notification.userInfo!["Custom"] as? String)
            self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
        }
    }
       
    @objc func TaskDetailsEdited(notification : NSNotification)
    {
        let objTask = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsProjectTask

         if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
         {
             let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
             self.arTasks[idx!].ProjectTaskName = objTask?.ProjectTaskName
             self.arTasks[idx!].ProjectTaskFlag = objTask?.Flag
             self.arTasks[idx!].TagsName = objTask?.TagsName
             self.arTasks[idx!].Reminder = objTask?.Reminder
             self.arTasks[idx!].DueDate = objTask?.DueDate
             self.arTasks[idx!].OriginalDueDate = notification.userInfo![TasksSubProjectsListKeys.OriginalDueDate] as? String
             self.arTasks[idx!].OriginalDueDateTime = notification.userInfo![TasksSubProjectsListKeys.OriginalDueDateTime] as? String
             self.arTasks[idx!].PrarentProjectId = objTask?.ParentId
             self.arTasks[idx!].ProjectName = objTask?.ParentProjectName
             self.arTasks[idx!].ProjectColor = objTask?.Color
             self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
         }
    }
    
    @objc func ProjectDetailsEdited(notification : NSNotification)
    {
         let objTask = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsProjectTask
         
         if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
         {
             let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
             self.arTasks[idx!].ProjectTaskFlag = objTask?.Flag
             self.arTasks[idx!].TagsName = objTask?.TagsName
             self.arTasks[idx!].DueDate = objTask?.DueDate
             self.arTasks[idx!].PrarentProjectId = objTask?.ParentId
             self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
         }
    }
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(self.SelectedType == SearchType.keyComment)
        {
              return self.arComments.count
        }
        else
        {
            return self.arTasks.count
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return UITableView.automaticDimension
    }
    
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath)
//    {
//        if(self.SelectedType == SearchType.keyComment)
//        {
//             let cell = tableView.dequeueReusableCell(withIdentifier: "CommentListTblCell", for: indexPath) as! CommentListTblCell
//            cell.lblCommentorName.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 20)! : UIFont(name: "Helvetica-Bold", size: 15)!)
//        }
//    }
        
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if(self.SelectedType == SearchType.keyComment)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CommentListTblCell", for: indexPath) as! CommentListTblCell
            cell.selectionStyle = .none
            
            if(UIDevice.current.userInterfaceIdiom == .pad) { cell.cns_date_width.constant = 170}
            let CmtObj = self.arComments[indexPath.row]
                                            
            cell.lblCommentorName.text = CmtObj.CommentBy
            cell.lblCommentDate.text = String(CmtObj.CommentDateTime)
            cell.lblCommentText.text = CmtObj.CommentText
            cell.cns_btnReplyHeight.constant = 7
          
            
            if(CmtObj.ProjectTaskType == PermissionFor.keyProject)
            {
                cell.cns_title_left_margin.constant = 10
                cell.cns_icon_height.constant = 20
            }
            else
            {
                cell.cns_title_left_margin.constant = 0
                cell.cns_icon_height.constant = 0
            }
            cell.cns_title_height.constant = 20
            cell.cns_title_bottom_margin.constant = 6
            cell.lblProjectTaskTitle.text = CmtObj.ProjectTaskName
            
            cell.btnReply.isHidden = true
//            cell.btnReply.tag = indexPath.row
//            cell.btnReply.addTarget(self, action: #selector(btnReplyClicked(_:)), for: .touchUpInside)
//            cell.tag = indexPath.row
//            cell.LongPressGesture.delegate = self
//            cell.LongPressGesture.addTarget(self, action: #selector(LongPressPerformed(_:)))
//            cell.TapGesture.addTarget(self, action: #selector(ImgClickedPerformed(_:)))
        
                
            if(CmtObj.CommentLevel == 1)
            {
                cell.cns_name_leading.constant = 15
            }
            else
            {
                cell.cns_name_leading.constant = 55
            }
        
            cell.imgComment.tag = indexPath.row
            cell.btnPlay.tag = indexPath.row
            cell.btnPlay.addTarget(self, action:#selector(PlayCommentVideo(_:)), for: .touchUpInside)
            cell.btnPlay.isHidden = true
            cell.cns_img_height.constant = (CmtObj.DocumentType == "") ? 0 : 130
            //cell.lblCommentorName.font = UIFont(name: "Helvetica-Bold", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)
            
            if(CmtObj.DocumentType == "video")
            {
                cell.btnPlay.isHidden = false
                //cell.imgComment!.sd_imageIndicator = SDWebImageActivityIndicator.gray
                cell.imgComment!.sd_setImage(with: URL(string: CmtObj.DocumentThumbURL )!, placeholderImage: nil, options: .refreshCached, completed: { (image, err, cacheType, url) in
                
                        if let img = image
                        {
                            cell.cns_img_width.constant = (img.size.width * cell.cns_img_height.constant)/img.size.height
                                  //.scaleAndRotateImages()
                        }
                })
            }
            else if(CmtObj.DocumentType == "image")
            {

                cell.imgComment!.sd_setImage(with: URL(string: CmtObj.DocumentURL)!, placeholderImage: nil, options: .refreshCached, completed: { (image, err, cacheType, url) in
                    if let img = image
                    {
//                        CmtObj.DocumentThumb = img
                        cell.cns_img_width.constant = (img.size.width * cell.cns_img_height.constant)/img.size.height
//                        cell.layoutIfNeeded()
//                            if(self.tblCommentList.visibleCells.contains(cell))
//                            {
//                                self.tblCommentList.reloadRows(at: [indexPath], with: .none)
//                            }
                    }
                    
                })
            }
            return cell
        }
        
        let taskObj = self.arTasks[indexPath.row]
        if(taskObj.ProjectTaskType == "task")
        {
                let cell = tableView.dequeueReusableCell(withIdentifier: "TasksListTblCell", for: indexPath) as! TasksListTblCell
                cell.selectionStyle = .none
            
                if(taskObj.MemberNames.count == 0 || !taskObj.MemberNames.contains(","))
                {
                    cell.btnMember.setImage(nil, for: .normal)
                    if(taskObj.MemberNames.count == 0)
                    {
                        cell.btnMember.setTitle(String(taskObj.CreatorName.prefix(1)), for: .normal)
                    }
                    else
                    {
                        cell.btnMember.setTitle(String(taskObj.MemberNames.prefix(1)), for: .normal)
                    }
                }
                else
                {
                    cell.btnMember.setImage(UIImage(named: "icon_multi_user"), for: .normal)
                    cell.btnMember.setTitle("", for: .normal)
                }
                
                //cell.btnMember.addTarget(self, action: #selector(btnEditMembersClicked(_:)), for: .touchUpInside)
                
                if(taskObj.ProjectName.count > 0)
                {
                        cell.cns_projectDetails_height.constant = 15
                        cell.vw_projectColor.isHidden = false
                        cell.vw_projectColor.backgroundColor = UIColor(hex: taskObj.ProjectColor)
                        cell.lblProjectTitle.text = taskObj.ProjectName
                        cell.cns_projectDetails_top_padding.constant = 5
                }
                else
                {
                        cell.cns_projectDetails_height.constant = 0
                        cell.vw_projectColor.isHidden = true
                        cell.cns_projectDetails_top_padding.constant = 0
                }
                //cell.btnSelection.isHidden = (taskObj.IsTaskAssignedToMe == 1) ? false : true
                cell.btnProjectIcon.isHidden = true
                if(taskObj.ProjectTaskStatus == 3)
                {
                    cell.btnSelection.isHidden = false
                    cell.btnSelection.setBackgroundImage(UIImage(named: "icon_add_contact_selected"), for: .normal)
                }
                else
                {
                      cell.btnSelection.isHidden = true
                }
                //cell.btnSelection.tag = indexPath.row
            
//                cell.lblFirstTagName.tag = indexPath.row
//                cell.lblFirstTagName.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
//                cell.lblPlusTagCount.tag = indexPath.row
//                cell.lblPlusTagCount.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
                           
                cell.btnRepeatIcon.isHidden = (taskObj.Repeat.count == 0 || taskObj.Repeat.lowercased() == "never") ? true : false
            
                if(taskObj.isEditExpanded == 1)
                {
                    cell.cns_options_bar_height.constant = 36
                    cell.cns_option_icon_height.constant = 32
                    cell.vw_OptionContainer.isHidden = false
                }
                else
                {
                    cell.cns_options_bar_height.constant = 0
                    cell.cns_option_icon_height.constant = 0
                    cell.vw_OptionContainer.isHidden = true
                }
            
                cell.btn_edit.tag = indexPath.row
                cell.btn_edit.addTarget(self, action: #selector(btnEditClicked(_:)), for: .touchUpInside)
            
                cell.btn_schedule.tag = indexPath.row
                cell.btn_schedule.addTarget(self, action: #selector(btnScheduleDateClicked(_:)), for: .touchUpInside)
                cell.btn_reminder.tag = indexPath.row
                cell.btn_reminder.addTarget(self, action: #selector(btnScheduleRemndClicked(_:)), for: .touchUpInside)
                cell.btn_attachment_icon.tag = indexPath.row
                cell.btn_attachment_icon.addTarget(self, action: #selector(btnAttachmentClicked(_:)), for: .touchUpInside)
            
                cell.btn_comment_icon.tag = indexPath.row
                cell.btn_comment.tag = indexPath.row
                cell.btn_comment_icon.addTarget(self, action: #selector(btnCommentClicked(_:)), for: .touchUpInside)
                cell.btn_comment.addTarget(self, action: #selector(btnCommentClicked(_:)), for: .touchUpInside)
            
                cell.lblTaskTitle.text = taskObj.ProjectTaskName
                cell.lblTaskDate.text = taskObj.DueDate
                cell.cns_date_right_margin.constant = (taskObj.DueDate == "") ? 0 : 10
            
                cell.lblTaskDate.textColor = (taskObj.IsOverdue == 1) ? UIColor.ColorCodes.OverdueColor : UIColor.ColorCodes.themeGoColor
                                
                cell.btn_attachment_icon.setTitle("\(taskObj.DocumentCount!)", for: .normal)
                cell.btn_comment_icon.setTitle("\(taskObj.CommentCount!)", for: .normal)
            
                switch taskObj.ProjectTaskFlag
                {
                         case 1:
                             cell.img_flag.setImage(UIImage(named: "icon_flag_red"), for: .normal)
                         case 2:
                             cell.img_flag.setImage(UIImage(named: "icon_flag_yellow"), for: .normal)
                         case 3:
                             cell.img_flag.setImage(UIImage(named: "icon_flag_blue"), for: .normal)
                         case 4:
                             cell.img_flag.setImage(UIImage(named: "icon_flag_gray"), for: .normal)
                         default:
                             cell.img_flag.setImage(UIImage(named: "icon_flag_gray"), for: .normal)
                }
                  
//                let lastTagWidth = 25
//                if(taskObj.TagsName.count == 0)
//                {
//                      cell.lblFirstTagName.isHidden = true
//                      cell.lblPlusTagCount.isHidden = true
//                }
//                else
//                {
//                      cell.lblFirstTagName.isHidden = false
//                      let ar = taskObj.TagsName.split(separator: ",")
//                      cell.lblFirstTagName.setTitle(" \(String(ar[0])) ", for: .normal)
//
//                      if(ar.count == 1)
//                      {
//                         cell.lblPlusTagCount.isHidden = true
//                      }
//                      else
//                      {
//                           cell.lblPlusTagCount.setTitle(" +\(ar.count-1) ", for: .normal)
//                          cell.lblPlusTagCount.isHidden = false
//                          //lastTagWidth = 30
//                      }
//                }
//
//                cell.cns_FirstTagWidth.constant = UIScreen.main.bounds.size.width - 13 - CGFloat(lastTagWidth) - (91 + cell.cns_commentWidth.constant + cell.cns_attachmentWidth.constant + cell.lblTaskDate.intrinsicContentSize.width)
                    
                return cell
        }
        else
        {
                let cell = tableView.dequeueReusableCell(withIdentifier: "TasksPageProjectsListTblCell", for: indexPath) as! TasksPageProjectsListTblCell
                cell.selectionStyle = .none
            
                if(taskObj.ProjectName.count > 0)
                {
                        cell.cns_projectDetails_height.constant = 15
                        cell.vw_projectColor.isHidden = false
                        cell.vw_projectColor.backgroundColor = UIColor(hex: taskObj.ProjectColor)
                        cell.lblProjectTitle.text = taskObj.ProjectName
                        cell.cns_projectDetails_top_padding.constant = 5
                }
                else
                {
                        cell.cns_projectDetails_height.constant = 0
                        cell.vw_projectColor.isHidden = true
                        cell.cns_projectDetails_top_padding.constant = 0
                }
            
                if(taskObj.ProjectTaskStatus == 3 || taskObj.ProjectTaskStatus == 4 || taskObj.ProjectTaskStatus == 5)
                {
                   cell.img_ProjectStatus.image = (taskObj.ProjectTaskStatus == 3) ? UIImage(named: "icon_show_complete") : ( (taskObj.ProjectTaskStatus == 4) ? UIImage(named: "icon_show_review") : UIImage(named: "icon_show_onhold"))
                   cell.cns_ImgReviewHeight.constant = 17
                   cell.cns_ImgReviewLeft.constant = 5
                }
                else
                {
                   cell.cns_ImgReviewHeight.constant = 0
                   cell.cns_ImgReviewLeft.constant = 1
                }
                cell.btnProjectIcon.isHidden = false
                cell.btnSelection.isHidden = true
            
//                cell.lblFirstTagName.tag = indexPath.row
//                cell.lblFirstTagName.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
//                cell.lblPlusTagCount.tag = indexPath.row
//                cell.lblPlusTagCount.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
            
                cell.btnRepeatIcon.isHidden = (taskObj.Repeat.count == 0 || taskObj.Repeat.lowercased() == "never") ? true : false
              
                cell.btn_attachment_icon.tag = indexPath.row
                cell.btn_attachment_icon.addTarget(self, action: #selector(btnAttachmentClicked(_:)), for: .touchUpInside)
            
                cell.btn_comment_icon.tag = indexPath.row
                cell.btn_comment_icon.addTarget(self, action: #selector(btnCommentClicked(_:)), for: .touchUpInside)
            
                cell.lblTaskTitle.text = taskObj.ProjectTaskName
                cell.lblTaskDate.text = taskObj.DueDate
                cell.cns_date_right_margin.constant = (taskObj.DueDate == "") ? 0 : 10
            
                cell.lblTaskDate.textColor = (taskObj.IsOverdue == 1) ? UIColor.ColorCodes.OverdueColor : UIColor.ColorCodes.themeGoColor
                
                cell.btn_attachment_icon.setTitle("\(taskObj.DocumentCount!)", for: .normal)
                cell.btn_comment_icon.setTitle("\(taskObj.CommentCount!)", for: .normal)
                        
                switch taskObj.ProjectTaskFlag
                {
                      case 1:
                          cell.img_flag.setImage(UIImage(named: "icon_flag_red"), for: .normal)
                      case 2:
                          cell.img_flag.setImage(UIImage(named: "icon_flag_yellow"), for: .normal)
                      case 3:
                          cell.img_flag.setImage(UIImage(named: "icon_flag_blue"), for: .normal)
                      case 4:
                          cell.img_flag.setImage(UIImage(named: "icon_flag_gray"), for: .normal)
                      default:
                          cell.img_flag.setImage(UIImage(named: "icon_flag_gray"), for: .normal)
                }
                 
//                let lastTagWidth = 25
//                if(taskObj.TagsName.count == 0)
//                {
//                      cell.lblFirstTagName.isHidden = true
//                      cell.lblPlusTagCount.isHidden = true
//                }
//                else
//                {
//                      cell.lblFirstTagName.isHidden = false
//                      let ar = taskObj.TagsName.split(separator: ",")
//                      cell.lblFirstTagName.setTitle(" \(String(ar[0])) ", for: .normal)
//                      
//                      if(ar.count == 1)
//                      {
//                         cell.lblPlusTagCount.isHidden = true
//                      }
//                      else
//                      {
//                          cell.lblPlusTagCount.setTitle(" +\(ar.count-1) ", for: .normal)
//                          cell.lblPlusTagCount.isHidden = false
//                          //lastTagWidth = 30
//                      }
//                }
//
//                cell.cns_FirstTagWidth.constant = UIScreen.main.bounds.size.width - 13 - CGFloat(lastTagWidth) - (91 + cell.cns_commentWidth.constant + cell.cns_attachmentWidth.constant + cell.lblTaskDate.intrinsicContentSize.width)
            
                return cell
        }
                      
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool
    {
        return false
    }
       
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]?
    {
       let deleteAction = UITableViewRowAction(style: .default, title: "Delete") { action, index in
           print("Delete")
         
         let taskObj = self.arTasks[indexPath.row]
        
         var AllowedToView = false
                
          if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 &&  taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyCreator)
          {
              self.showMessageAlert(message: "You are not allowed to delete project.")
          }
          else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyCreator)
          {
              self.showMessageAlert(message: "You are not allowed to delete project.")
          }
          else if(taskObj.ProjectTaskType == "task" &&  taskObj.IsProjectTaskCreator == 0)
          {
              if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyCreator)
              {
                  self.showMessageAlert(message: "You are not allowed to delete task.")
              }
              else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyTaskMembers)
              {
                  self.showMessageAlert(message: "You are not allowed to delete task.")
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
          
          if(AllowedToView == true)
          {
            //if(taskObj.ProjectTaskType == "task")
            //{
                let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure to delete \(taskObj.ProjectTaskType!)?", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action) in
                    self.SelectedIndex = index.row
                    self.CallDeleteTaskService()
                 }))
                alert.addAction(UIAlertAction(title: "No", style: .default, handler: { (action) in
                }))

                DispatchQueue.main.async
                {
                    if(UIDevice.current.model.range(of: "iPad") != nil)
                    {
                        alert.popoverPresentationController?.sourceView = self.view
                        alert.popoverPresentationController?.sourceRect = self.view.bounds
                        self.present(alert, animated: true, completion: nil)
                    }
                    else
                    {
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            //}
          }
           
       }
       
       return [deleteAction]
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
//        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
//        let isExpanded = taskObj.isExpanded
//
//        if(self.isInSearchMode)
//        {
//            self.SearchedTasks.forEach({ $0.isExpanded = 0 })
//        }
//        else
//        {
//            self.arTasks.forEach({ $0.isExpanded = 0 })
//        }
//
//        if(taskObj.ProjectTaskType == "task")
//        {
//            taskObj.isExpanded = (isExpanded == 1) ? 0 : 1
//            self.TaskIndexForOperations = indexPath.row
//            tableView.reloadData()
//        }
//        else
        
        if(self.SelectedType == SearchType.keyComment)
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "CommentListVC") as! CommentListVC
            vc.ProjectTaskId =  self.arComments[indexPath.row].ProjectTaskId
            vc.PrjName = self.arComments[indexPath.row].ProjectTaskName
            self.navigationController?.pushViewController(vc, animated: false)
            return
        }
        
        let objTask = self.arTasks[indexPath.row]
        
        if(objTask.ProjectTaskType == "project")
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
            vc.PrjName = objTask.ProjectTaskName
            vc.PrjId = objTask.ProjectTaskId
            vc.ListFor = "Projects"
            //vc.isFromSearch = true
            vc.status = objTask.ProjectTaskStatus
            self.navigationController?.pushViewController(vc, animated: false)
        }
        else if(objTask.ProjectTaskType == "task")
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
            if(objTask.PrarentProjectId == 0)
            {
                vc.PrjName = "Inbox"
                vc.ListFor = "Inbox"
                if(objTask.ProjectTaskStatus == 3)
                {
                    vc.NeedToShowCompletedTask = true
                }
            }
            else
            {
                vc.PrjName = objTask.ProjectName
                vc.PrjId = objTask.PrarentProjectId
                vc.ListFor = "Projects"
                vc.status = objTask.ProjectStatus
                if(objTask.ProjectTaskStatus == 3)
                {
                    vc.NeedToShowCompletedTask = true
                }
            }
            vc.isFromSearch = true
            vc.SelectedIdForHighlight = objTask.ProjectTaskId
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
    
    func CallDeleteTaskService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        let taskObj = self.arTasks[self.SelectedIndex]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_task_api, parameters: [DeleteTaskKey.keyTaskId : taskObj.ProjectTaskId! ]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    
                    self.arTasks.remove(at: self.SelectedIndex)
                    self.tblTasks.deleteRows(at: [IndexPath(row: self.SelectedIndex, section: 0)] , with: .none)
                    
                    if(taskObj.ProjectTaskType == "task")
                    {
//                        var dict : [AnyHashable : Any] = [:]
//                        dict["Decrement"] = 1
//                        dict[PushNotificationKeysConstant.keyParentId] = taskObj.PrarentProjectId
//                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
                    }
                    else
                    {
                        var dict : [AnyHashable : Any] = [:]
                        dict[PushNotificationKeysConstant.keyId] = taskObj.ProjectTaskId
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: dict)
                    }
                    
                    AppDelegate.sharedDelegate().window?.makeToast("\(taskObj.ProjectTaskType == "task" ? "Task" : "Project" ) Deleted Successfully.")
                }
            }
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    func DeleteConfirm(alert: UIAlertAction!)
    {
        
       if(self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyCreator)
       {
           self.showMessageAlert(message: "You are not allowed to delete project.")
       }
       else if(self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyDelete]!.stringValue == PermissionTo.keyCreator)
       {
           self.showMessageAlert(message: "You are not allowed to delete project.")
       }
       else
       {
            let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure to delete Project?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action) in
                self.isCurrentProjectDeletion = true
                self.CallDeleteTaskService()
             }))
            alert.addAction(UIAlertAction(title: "No", style: .default, handler: { (action) in
            }))

            DispatchQueue.main.async
            {
                if(UIDevice.current.model.range(of: "iPad") != nil)
                {
                    alert.popoverPresentationController?.sourceView = self.view
                    alert.popoverPresentationController?.sourceRect = self.view.bounds
                    self.present(alert, animated: true, completion: nil)
                }
                else
                {
                    self.present(alert, animated: true, completion: nil)
                }
            }
       }
    }
    
    func checkEditTaskPermission(taskObj : clsTasks_SubProjectsList, CheckFor : String = "") -> Bool
    {
        var AllowedToView = false
        if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 &&  taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to edit \(CheckFor == "" ? "project" : CheckFor).")
        }
        else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to edit \(CheckFor == "" ? "project" : CheckFor).")
        }
        else if(taskObj.ProjectTaskType == "task" &&  taskObj.IsProjectTaskCreator == 0)
        {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyCreator)
            {
                self.showMessageAlert(message: "You are not allowed to edit \(CheckFor == "" ? "task" : CheckFor).")
            }
            else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyTaskMembers)
            {
                self.showMessageAlert(message: "You are not allowed to edit \(CheckFor == "" ? "task" : CheckFor).")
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
        return AllowedToView
    
    }
    

    
    @IBAction func btnEditClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
        
            let taskObj = self.arTasks[indexPath.row]
            let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj)
            
            if(AllowedToView == true)
            {
    //            self.showMessageAlert(message: "Work is in progress for edit.")
                if(taskObj.ProjectTaskType == "project")
                {
                    let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "EditProjectVC") as! EditProjectVC
                    vc.ProjectTaskId = taskObj.ProjectTaskId
                    vc.level = taskObj.ProjectTaskLevel
                    vc.isCreator = taskObj.IsProjectTaskCreator
                    self.navigationController?.pushViewController(vc, animated: false)
                }
                else if(taskObj.ProjectTaskType == "task")
                {
    //                self.showMessageAlert(message: "Work is in progress for edit.")
                    let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "EditTaskVC") as! EditTaskVC
                    vc.ProjectTaskId = taskObj.ProjectTaskId
                    vc.level = taskObj.ProjectTaskLevel
                    vc.isCreator = taskObj.IsProjectTaskCreator
                    vc.isTaskAssignedToMe = taskObj.IsTaskAssignedToMe
                    self.navigationController?.pushViewController(vc, animated: false)
                }
            }
        }
    }
    
    @IBAction func btnScheduleDateClicked(_ sender: Any)
    {
        let taskObj = self.arTasks[self.TaskIndexForOperations]
        let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj)
        if(AllowedToView == true)
        {
           self.AddSchOptionsView(viewTobeAdded: self.vw_DatePickerContainer)
           let dateFormatter = DateFormatter()
           let objTask = self.arTasks[self.TaskIndexForOperations]
           var datestr = ""
           let date = Date()
           if(objTask.OriginalDueDate.count > 0)
           {
                datestr = objTask.OriginalDueDate
                dateFormatter.dateFormat = "yyyy-MM-dd"
           }
           if(objTask.OriginalDueDateTime.count > 0)
           {
                dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
                datestr = datestr + " \(objTask.OriginalDueDateTime!)"
           }
           
           dateFormatter.locale = self.dtPicker.locale
           //"dd MMM YYYY hh:mm a"
           // HH:mm:ss z
           if(datestr.count > 0)
           {
               let dt = dateFormatter.date(from: datestr)
               dateFormatter.dateFormat =  "yyyy-MM-dd hh:mm a"
               let yourDate = dateFormatter.string(from: dt!)

               print(yourDate)
               self.dtPicker.date = dateFormatter.date(from: yourDate)!
               self.vw_DateSelWithRemove.isHidden = false
           }
           else
           {
               self.vw_DateSelWithRemove.isHidden = true
               self.dtPicker.date = date
           }
        }
    }
       
    @IBAction func btnScheduleRemndClicked(_ sender: Any)
    {
        let taskObj = self.arTasks[self.TaskIndexForOperations]
        let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj)
        if(AllowedToView == true)
        {
           let objTask = self.arTasks[self.TaskIndexForOperations]
           self.cns_schedule_custom_height.constant = 0
           self.AddSchOptionsView(viewTobeAdded: self.vw_ReptRemndContainer)
           self.pck_ScheduleReptRemnd.reloadComponent(0)
           if(objTask.Reminder.count > 0)
           {
            self.pck_ScheduleReptRemnd.selectRow(AppDelegate.sharedDelegate().arReminderOptions.firstIndex(of:objTask.Reminder)!, inComponent: 0, animated: false)
           }
           else
           {
              self.pck_ScheduleReptRemnd.selectRow(0, inComponent: 0, animated: false)
           }
        }
    }
    
    @IBAction func btnAttachmentClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            var AllowedToView = false
            let taskObj = self.arTasks[indexPath.row]
            
            if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 &&  taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyCreator)
            {
            }
            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyCreator)
            {
            }
            else if(taskObj.ProjectTaskType == "task" && taskObj.IsProjectTaskCreator == 0)
            {
                if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyCreator)
                    {
                    }
                    else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyTaskMembers)
                    {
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
            
            if(AllowedToView == true)
            {
                   let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "DocumentsListVC") as! DocumentsListVC
                   vc.ProjectTaskId = taskObj.ProjectTaskId
                   vc.PrjName = taskObj.ProjectTaskName
                   vc.MemberNames = ""
                   vc.type = taskObj.ProjectTaskType
                   vc.level = taskObj.ProjectTaskLevel
                   vc.isCreator = taskObj.IsProjectTaskCreator
                   vc.isAssignedToMe = taskObj.IsTaskAssignedToMe
                   self.navigationController?.pushViewController(vc, animated: false)
            }
            else
            {
                   self.showMessageAlert(message: "You are not allowed to view attachments.")
            }
        }
    }
    
    @IBAction func btnCommentClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            var AllowedToView = false
            let taskObj = self.arTasks[indexPath.row]
            
            if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 && taskObj.IsProjectTaskCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyCreator)
            {
            }
            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyCreator)
            {
            }
            else if(taskObj.ProjectTaskType == "task" &&  taskObj.IsProjectTaskCreator == 0)
            {
                if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyCreator)
                {
                }
                else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyTaskMembers)
                {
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
            
            if(AllowedToView == true)
            {
                let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "CommentListVC") as! CommentListVC
                vc.ProjectTaskId = taskObj.ProjectTaskId
                vc.PrjName = taskObj.ProjectTaskName
                vc.MemberNames = ""
                vc.type = taskObj.ProjectTaskType
                vc.level = taskObj.ProjectTaskLevel
                vc.isCreator = taskObj.IsProjectTaskCreator
                vc.isAssignedToMe = taskObj.IsTaskAssignedToMe
                self.navigationController?.pushViewController(vc, animated: false)
            }
            else
            {
                self.showMessageAlert(message: "You are not allowed to view comments.")
            }
        }
    }
    
    func AddSchOptionsView(viewTobeAdded : UIView)
    {
        self.view.endEditing(true)
        self.vw_clearBG.isHidden = false
        self.vw_Title.isUserInteractionEnabled = false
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
    
    func checkEditMemberPermission(taskObj : clsTasks_SubProjectsList) -> Bool
    {
        var AllowedToView = false
        if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 &&  taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to edit members.")
        }
        else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to edit members.")
        }
        else if(taskObj.ProjectTaskType == "task" &&  taskObj.IsProjectTaskCreator == 0)
        {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
            {
                self.showMessageAlert(message: "You are not allowed to edit members.")
            }
            else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyTaskMembers)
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
        return AllowedToView
    }
    
    @IBAction func btnCancelSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_Title.isUserInteractionEnabled = true
        self.vw_ReptRemndContainer.removeFromSuperview()
    }
    @IBAction func btnAddSchReptRemndClicked(_ sender: Any)
    {
        self.CallUpdateReminderService(reminder: AppDelegate.sharedDelegate().arReminderOptions[self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)])
        
    }
    
    @IBAction func btnCancelDateClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_Title.isUserInteractionEnabled = true
        self.vw_DatePickerContainer.removeFromSuperview()
    }
    
    @IBAction func btnRemoveDateClicked(_ sender: Any)
    {
        self.OnlyDate = ""
        self.OnlyTime = ""
        
        self.CallUpdateDueDateService()
    }
        
    @IBAction func btnAddDateClicked(_ sender: Any)
    {
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd hh:mm a"
        
        let myString = formatter.string(from: self.dtPicker.date)
        let yourDate = formatter.date(from: myString)
        
        formatter.dateFormat = "dd MMM YYYY"
        self.OnlyDate = formatter.string(from: yourDate!)
        formatter.dateFormat = "HH:mm"
        self.OnlyTime = formatter.string(from: yourDate!)
        
        self.CallUpdateDueDateService()
          
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int
    {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int
    {
        return AppDelegate.sharedDelegate().arReminderOptions.count
    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView
    {
        var pickerLabel: UILabel? = (view as? UILabel)
        if pickerLabel == nil {
            pickerLabel = UILabel()
            pickerLabel?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23)! : UIFont(name: "Helvetica", size: 18)!)
            pickerLabel?.textAlignment = .center
        }
        pickerLabel?.text = AppDelegate.sharedDelegate().arReminderOptions[row]

        pickerLabel?.textColor = UIColor.ColorCodes.themeBlkColor

        return pickerLabel!
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat
    {
        return (UIDevice.current.userInterfaceIdiom == .pad) ? 44.0 : 30.0
    }
    
    func CallSearchListService()
    {        
         self.stck_container.isUserInteractionEnabled = false
         self.tblTasks.isUserInteractionEnabled = false
         self.act_indicator.startAnimating()
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.search_list_api, parameters: [SearchListKey.keySearchText : self.scrBar.text!, SearchListKey.keyType : self.SelectedType]) { (response) in
            
             self.act_indicator.stopAnimating()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    print("success")
                    self.arTasks.removeAll()
                    self.arComments.removeAll()
                    self.tblTasks.reloadData()
                    
                    if(self.SelectedType == SearchType.keyComment)
                    {
                         self.arComments.append(contentsOf: response.result[MainResponseCodeConstant.keySearchResultList].arrayValue.compactMap(clsComment.init))
                    }
                    else
                    {
                        self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keySearchResultList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                    }
                     //self.tblTasks.reloadData()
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
            
            self.tblTasks.reloadData()
            self.stck_container.isUserInteractionEnabled = true
            self.tblTasks.isUserInteractionEnabled = true
         }
    }
    
   func searchBarSearchButtonClicked(_ searchBar: UISearchBar)
   {
        self.scrBar.resignFirstResponder()
            //if(searchText.replacingOccurrences(of: " ", with: "").count == 0)
            if(self.scrBar.text!.count > 0)
            {
//                self.scrBar.resignFirstResponder()
                self.CallSearchListService()
            }
            else
            {
                self.arTasks.removeAll()
                self.arComments.removeAll()
                self.tblTasks.reloadData()
            }
    }
        
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            //self.isInSearchMode = false
            self.scrBar.resignFirstResponder()
            self.scrBar.text = ""
            self.arTasks.removeAll()
            self.arComments.removeAll()
            self.tblTasks.reloadData()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        //if(searchText.replacingOccurrences(of: " ", with: "").count == 0)
//        if(searchText.count > 0)
//        {
//            self.SearchedTasks = self.arTasks.filter({ ($0.ProjectTaskName.lowercased().contains(searchText.lowercased()) || $0.DueDate.lowercased().contains(searchText.lowercased())) })
//            self.isInSearchMode = true
//            self.tblTasks.reloadData()
//            self.CallSearchListService()
//        }
//        else
//        {
//            self.arTasks.removeAll()
//            self.arComments.removeAll()
//            self.tblTasks.reloadData()
//        }
//        else
//        {
//           self.isInSearchMode = false
//           self.scrBar.resignFirstResponder()
//           self.tblContactList.reloadData()
//        }
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        print("=========== Editing Done=================")
    }
    
    func CallUpdateReminderService(reminder : String)
    {
        self.view.isUserInteractionEnabled = false
        self.view.bringSubviewToFront(self.act_indicator)
        self.act_indicator.startAnimating()
        let objTask = self.arTasks[self.TaskIndexForOperations]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_reminder_api, parameters: [UpdateReminderParam.keyProjectTaskId: objTask.ProjectTaskId! , UpdateReminderParam.keyReminder : reminder]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
             self.vw_Title.isUserInteractionEnabled = true
             self.vw_ReptRemndContainer.removeFromSuperview()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    
                     objTask.Reminder = reminder
                     self.view.makeToast("Reminder Updated Successfully.")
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
    
    func CallUpdateDueDateService()
    {
        self.view.isUserInteractionEnabled = false
        self.view.bringSubviewToFront(self.act_indicator)
        self.act_indicator.startAnimating()
        let objTask = self.arTasks[self.TaskIndexForOperations]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_due_date_api, parameters: [UpdateReminderParam.keyProjectTaskId: objTask.ProjectTaskId! , UpdateDueDateParam.keyDueDate : self.OnlyDate, UpdateDueDateParam.keyDueDateTime : self.OnlyTime]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
             self.vw_Title.isUserInteractionEnabled = true
             self.vw_DatePickerContainer.removeFromSuperview()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    
                     objTask.DueDate = response.result[TasksSubProjectsListKeys.DueDate].stringValue
                     objTask.OriginalDueDate = response.result[TasksSubProjectsListKeys.OriginalDueDate].stringValue
                     objTask.OriginalDueDateTime = response.result[TasksSubProjectsListKeys.OriginalDueDateTime].stringValue
                     self.view.makeToast("Due Date Updated Successfully.")
                     self.tblTasks.reloadRows(at: [IndexPath(row: self.TaskIndexForOperations, section: 0)], with: .none)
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
    
    override func viewDidLayoutSubviews()
    {
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField
        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.layer.backgroundColor = UIColor.white.cgColor
        textFieldInsideSearchBar?.layer.cornerRadius = 7
        self.scrBar.layoutIfNeeded()
        self.scrBar.layoutSubviews()
    }
    
    @IBAction func btnTasksClicked(_ sender: Any)
    {
        self.stck_container.subviews.forEach({ $0.backgroundColor = UIColor.clear })
        self.stck_container.viewWithTag(4)?.backgroundColor = UIColor.ColorCodes.themeGoColor
        self.SelectedType = SearchType.keyTask
        self.CallToSearchService()
    }
    
    @IBAction func btnProjectsClicked(_ sender: Any)
    {
        self.stck_container.subviews.forEach({ $0.backgroundColor = UIColor.clear })
        self.stck_container.viewWithTag(1)?.backgroundColor = UIColor.ColorCodes.themeGoColor
        self.SelectedType = SearchType.keyProject
        self.CallToSearchService()
    }
    
    @IBAction func btnCommentsClicked(_ sender: Any)
    {
        self.stck_container.subviews.forEach({ $0.backgroundColor = UIColor.clear })
        self.stck_container.viewWithTag(2)?.backgroundColor = UIColor.ColorCodes.themeGoColor
        self.SelectedType = SearchType.keyComment
        self.CallToSearchService()
    }
    
    @IBAction func btnTagsClicked(_ sender: Any)
    {
        self.stck_container.subviews.forEach({ $0.backgroundColor = UIColor.clear })
        self.stck_container.viewWithTag(3)?.backgroundColor = UIColor.ColorCodes.themeGoColor
        self.SelectedType = SearchType.keyTags
        self.CallToSearchService()
    }
   
    func CallToSearchService()
    {
        self.scrBar.resignFirstResponder()
        if(self.scrBar.text!.count > 0)
        {
            self.CallSearchListService()
        }
        else
        {
            self.arTasks.removeAll()
            self.arComments.removeAll()
            self.tblTasks.reloadData()
        }
    }
    
    @objc func PlayCommentVideo(_ sender : Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            let objCmt = self.arComments[indexPath.row]
            let videoURL = URL(string: objCmt.DocumentURL)
            let player = AVPlayer(url: videoURL!)
            let playerViewController = AVPlayerViewController()
            playerViewController.player = player
            self.present(playerViewController, animated: true) {
                playerViewController.player!.play()
            }
        }
    }

}
