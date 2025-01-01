//
//  ReviewListVC.swift
//  iTask
//
//  Created by Intelli on 2020-04-02.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit

class ReviewListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate
{
    
    @IBOutlet weak var tblTasks: UITableView!
    @IBOutlet weak var lblPageTitle: UILabel!
    @IBOutlet weak var vw_Title: UIView!
    @IBOutlet weak var scrBar: UISearchBar!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_clearBG: UIView!
    @IBOutlet var cns_FlagCancelButton_height: NSLayoutConstraint!
    @IBOutlet var vw_FlagContainer: UIView!
    @IBOutlet weak var tblFlags: UITableView!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    var arTasks : [clsTasks_SubProjectsList] = []
    var SearchedTasks : [clsTasks_SubProjectsList] = []
    var isInSearchMode = false
    var TaskIndexForOperations = 0
    var SelectedIndex = 0
    var SelectedFlag = 1
    var SelectedIndexForFlag = 0
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
       
    override func viewDidLoad() {
        super.viewDidLoad()
        //self.dtPicker.minimumDate = Date()
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
              self.cns_FlagCancelButton_height.constant = 40
        }
        
        self.CallReviewProjectsListService()
         
        self.tblTasks.register(UINib(nibName: "TasksPageProjectsListTblCell", bundle: nil), forCellReuseIdentifier: "TasksPageProjectsListTblCell")
        self.tblFlags.register(UINib(nibName: "AddTaskListingTblCell" , bundle: nil), forCellReuseIdentifier: "AddTaskListingTblCell")
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
        
        NotificationCenter.default.addObserver(self, selector: #selector(DocumentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(CommentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectNameEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectNameEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectStatusChanged), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(EditTagsDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTagsDone), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDetailsEdited), object: nil)
              
        // Do any additional setup after loading the view.
    }
    
    @objc func ProjectTaskDetailsEdited(notification : NSNotification)
    {
           if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
           {
               self.CallReviewProjectsListService()
           }
    }
    
    @objc func ProjectStatusChanged(notification : NSNotification)
    {
//        if(self.isInSearchMode)
//        {
//            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
//            {
//                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
//                self.SearchedTasks.remove(at: idx!)
//                self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//            }
//        }

        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
        {
             self.CallReviewProjectsListService()
//            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
//            self.arTasks.remove(at: idx!)
//            if(!self.isInSearchMode)
//            {
//                self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//            }
        }
    }
    
    @objc func DocumentCountUpdated(notification : NSNotification)
    {
        var matchedIndx : [Int] = []
        if(self.isInSearchMode)
        {
            matchedIndx = self.SearchedTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
            if(matchedIndx.count > 0)
            {
                self.SearchedTasks[matchedIndx[0]].DocumentCount = notification.userInfo![PushNotificationKeysConstant.keyAttachmentCount] as? Int
                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
            }
        }

        matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
        if(matchedIndx.count > 0)
        {
            self.arTasks[matchedIndx[0]].DocumentCount = notification.userInfo![PushNotificationKeysConstant.keyAttachmentCount] as? Int
            if(!self.isInSearchMode)
            {
                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
            }
        }
    }
    
    @objc func CommentCountUpdated(notification : NSNotification)
    {
        var matchedIndx : [Int] = []
        if(self.isInSearchMode)
        {
            matchedIndx = self.SearchedTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
        
            if(matchedIndx.count > 0)
            {
                if(notification.userInfo!["Add1Comment"] != nil)
                {
                    self.SearchedTasks[matchedIndx[0]].CommentCount = self.SearchedTasks[matchedIndx[0]].CommentCount + 1
                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
                }
                else
                {
                    self.SearchedTasks[matchedIndx[0]].CommentCount = notification.userInfo![PushNotificationKeysConstant.keyCmtCount] as? Int
                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
                }
            }
        }
     
        matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo!["ProjectTaskId"] as? Int}).map({ $0.offset })
    
        if(matchedIndx.count > 0)
        {
            if(notification.userInfo!["Add1Comment"] != nil)
            {
                self.arTasks[matchedIndx[0]].CommentCount = self.arTasks[matchedIndx[0]].CommentCount + 1
                if(!self.isInSearchMode)
                {
                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
                }
            }
            else
            {
                self.arTasks[matchedIndx[0]].CommentCount = notification.userInfo![PushNotificationKeysConstant.keyCmtCount] as? Int
                if(!self.isInSearchMode)
                {
                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
                }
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
        
        if(self.isInSearchMode)
        {
            for chId in ChildAr
            {
                if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(chId))
                {
                    let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: chId)
                    self.SearchedTasks.remove(at: idx!)
                    self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                }
            }
        }
        
        for chId in ChildAr
        {
             if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
             {
                let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: chId)
                self.arTasks.remove(at: idx!)
                if(!self.isInSearchMode)
                {
                    self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                }
             }
        }
    }
    
    @objc func EditTagsDone(notification : NSNotification)
    {
        if(self.isInSearchMode)
        {
            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
            {
                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
                self.SearchedTasks[idx!].TagsName = (notification.userInfo!["Custom"] as? String)
                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
            }
        }

        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
        {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
            self.arTasks[idx!].TagsName = (notification.userInfo!["Custom"] as? String)
            if(!self.isInSearchMode)
            {
                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
            }
        }
    }
    
    @objc func ProjectNameEdited(notification : NSNotification)
    {
        
        if(self.isInSearchMode)
        {
            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
            {
                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
                self.SearchedTasks[idx!].ProjectTaskName = (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)
                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
            }
        }

        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
        {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
            self.arTasks[idx!].ProjectTaskName = (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)
            if(!self.isInSearchMode)
            {
                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
            }
        }
    }
    
    @objc func ProjectDetailsEdited(notification : NSNotification)
    {
         let objTask = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsProjectTask
        
         if(self.isInSearchMode)
         {
            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
            {
                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
//               var UpdateDetails = false
               
//               if(self.ListFor == "Projects")
//               {
//                   if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
//                   {
//                       self.SearchedTasks.remove(at: idx!)
//                       self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                   }
//                   else
//                   {
//                       UpdateDetails = true
//                   }
//               }
//               else if(self.ListFor == "Priority")
//               {
//                   if(objTask?.Flag != self.PrjId)
//                   {
//                      self.SearchedTasks.remove(at: idx!)
//                      self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                   }
//                   else
//                   {
//                      UpdateDetails = true
//                   }
//               }
               
//               if(UpdateDetails == true)
//               {
                   self.SearchedTasks[idx!].ProjectTaskFlag = objTask?.Flag
                   self.SearchedTasks[idx!].TagsName = objTask?.TagsName
                   self.SearchedTasks[idx!].DueDate = objTask?.DueDate
                   self.SearchedTasks[idx!].PrarentProjectId = objTask?.ParentId
                   self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//               }
            }
         }
        
         
         if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
         {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
//            var UpdateDetails = false
            
//            if(self.ListFor == "Projects")
//            {
//                if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
//                {
//                    self.arTasks.remove(at: idx!)
//                    if(!self.isInSearchMode)
//                    {
//                         self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                    }
//                }
//                else
//                {
//                    UpdateDetails = true
//                }
//            }
//            else if(self.ListFor == "Priority")
//            {
//                if(objTask?.Flag != self.PrjId)
//                {
//                   self.arTasks.remove(at: idx!)
//                   if(!self.isInSearchMode)
//                   {
//                        self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                   }
//                }
//                else
//                {
//                   UpdateDetails = true
//                }
//            }
            
//             if(UpdateDetails == true)
//             {
                 self.arTasks[idx!].ProjectTaskFlag = objTask?.Flag
                 self.arTasks[idx!].TagsName = objTask?.TagsName
                 self.arTasks[idx!].DueDate = objTask?.DueDate
                 self.arTasks[idx!].PrarentProjectId = objTask?.ParentId
                 if(!self.isInSearchMode)
                 {
                     self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                 }
//             }
         }
        
    }
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblFlags)
        {
                   return AppDelegate.sharedDelegate().arFlagged.count
        }
        return (self.isInSearchMode) ? self.SearchedTasks.count : self.arTasks.count
    }
    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return UITableView.automaticDimension
//    }
        
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if(tableView == self.tblFlags)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AddTaskListingTblCell", for: indexPath) as! AddTaskListingTblCell
            cell.selectionStyle = .none
        
            if(indexPath.row == self.SelectedFlag - 1)
            {
                cell.contentView.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
            }
            else
            {
                cell.contentView.backgroundColor = UIColor.clear
            }
                        
            cell.lblTitle.text = AppDelegate.sharedDelegate().arFlagged[indexPath.row]
            if(indexPath.row == 0)
            {
                cell.imgIcon.image = UIImage(named: "icon_flag_red")
            }
            else if(indexPath.row == 1)
            {
                cell.imgIcon.image = UIImage(named: "icon_flag_yellow")
            }
            else if(indexPath.row == 2)
            {
                cell.imgIcon.image = UIImage(named: "icon_flag_blue")
            }
            else
            {
                cell.imgIcon.image = UIImage(named: "icon_flag_gray")
            }
            
            return cell
        }
        
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]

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
        
    
        if(taskObj.ProjectTaskStatus == 4)
        {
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
        
//        cell.lblFirstTagName.tag = indexPath.row
//        cell.lblFirstTagName.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
//        cell.lblPlusTagCount.tag = indexPath.row
//        cell.lblPlusTagCount.addTarget(self, action: #selector(btnEditTagsClicked(_:)), for: .touchUpInside)
        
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
        
        cell.img_flag.tag = indexPath.row
        cell.img_flag.addTarget(self, action: #selector(btnFlagClicked(_:)), for: .touchUpInside)
                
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
         
//        let lastTagWidth = 25
//        if(taskObj.TagsName.count == 0)
//        {
//              cell.lblFirstTagName.isHidden = true
//              cell.lblPlusTagCount.isHidden = true
//        }
//        else
//        {
//              cell.lblFirstTagName.isHidden = false
//              let ar = taskObj.TagsName.split(separator: ",")
//              cell.lblFirstTagName.setTitle(" \(String(ar[0])) ", for: .normal)
//
//              if(ar.count == 1)
//              {
//                 cell.lblPlusTagCount.isHidden = true
//              }
//              else
//              {
//                  cell.lblPlusTagCount.setTitle(" +\(ar.count-1) ", for: .normal)
//                  cell.lblPlusTagCount.isHidden = false
//                  //lastTagWidth = 30
//              }
//        }
//
//        cell.cns_FirstTagWidth.constant = UIScreen.main.bounds.size.width - 13 - CGFloat(lastTagWidth) - (91 + cell.cns_commentWidth.constant + cell.cns_attachmentWidth.constant + cell.lblTaskDate.intrinsicContentSize.width)
    
        return cell
                      
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool
    {
        if(tableView == self.tblFlags)
        {
             return false
        }
        return true
    }
       
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]?
    {
        let deleteAction = UITableViewRowAction(style: .default, title: "Delete") { action, index in
           print("Delete")
         
         let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
        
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
        if(tableView == self.tblFlags)
        {
            self.SelectedFlag = indexPath.row + 1
            self.tblFlags.reloadData()
            return
        }
        
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
        let isEditExpanded = taskObj.isEditExpanded
        
        if(self.isInSearchMode)
        {
            self.SearchedTasks.forEach({ $0.isEditExpanded = 0 })
        }
        else
        {
            self.arTasks.forEach({ $0.isEditExpanded = 0 })
        }
             
        if(taskObj.ProjectTaskType == "task")
        {
            taskObj.isEditExpanded = (isEditExpanded == 1) ? 0 : 1
            self.TaskIndexForOperations = indexPath.row
            tableView.reloadData()
        }
        else
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
            vc.PrjName = taskObj.ProjectTaskName
            vc.PrjId = taskObj.ProjectTaskId
            vc.ListFor = "Projects"
            vc.status = taskObj.ProjectTaskStatus
            self.navigationController?.pushViewController(vc, animated: false)
        }
        
    }
    
    func CallDeleteTaskService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.SelectedIndex] : self.arTasks[self.SelectedIndex]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_task_api, parameters: [DeleteTaskKey.keyTaskId : taskObj.ProjectTaskId! ]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                   
                    if(self.isInSearchMode)
                    {
                        self.SearchedTasks.remove(at: self.SelectedIndex)
                        if(self.arTasks.map({ $0.ProjectTaskId }).contains(taskObj.ProjectTaskId!))
                        {
                            self.arTasks.remove(at: self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: taskObj.ProjectTaskId!)!)
                        }
                    }
                    else
                    {
                        self.arTasks.remove(at: self.SelectedIndex)
                    }
                    self.tblTasks.deleteRows(at: [IndexPath(row: self.SelectedIndex, section: 0)] , with: .none)
                    
                   
                    var dict : [AnyHashable : Any] = [:]
                    dict[PushNotificationKeysConstant.keyId] = taskObj.ProjectTaskId
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: dict)
                    
                    AppDelegate.sharedDelegate().window?.makeToast("\(taskObj.ProjectTaskType == "task" ? "Task" : "Project" ) Deleted Successfully.")
                }
                
            }
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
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
    
    @IBAction func btnFlagClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
             let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj, CheckFor : "flag")
            if(AllowedToView == true)
            {
                self.SelectedIndexForFlag = indexPath.row
                self.AddSchOptionsView(viewTobeAdded: self.vw_FlagContainer)
                self.SelectedFlag = taskObj.ProjectTaskFlag
                self.tblFlags.reloadData()
            }
        }
    }
    
    @IBAction func btnCancelFlagClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_Title.isUserInteractionEnabled = true
        self.vw_FlagContainer.removeFromSuperview()
    }
    
    @IBAction func btnAddFlagClicked(_ sender: Any)
    {
        self.CallUpdatePriorityService()
        //self.CallUpdateReminderService(reminder: self.arReminderOptions[self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)])
    }
    
    @IBAction func btnEditTagsClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]

           let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj, CheckFor : "tags")
            
           if(AllowedToView == true)
           {
                let TagSelectionVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TagSelectionVC") as! TagSelectionVC
                if(taskObj.TagsName.count > 0)
                {
                    TagSelectionVC.arCurrentTags = taskObj.TagsName.split(separator: ",").map(String.init)
                }
                TagSelectionVC.CalledFrom = "QuickEdit"
                TagSelectionVC.PrjId = taskObj.ProjectTaskId
                self.navigationController?.pushViewController(TagSelectionVC, animated: false)
           }
        }
    }
    
    func AddSchOptionsView(viewTobeAdded : UIView)
    {
        self.view.endEditing(true)
        self.vw_clearBG.isHidden = false
        self.vw_Title.isUserInteractionEnabled = false
        let wd = UIScreen.main.bounds.size.width
        viewTobeAdded.frame = CGRect(x: (wd - pickerWidth)/2, y: ((UIScreen.main.bounds.size.height - viewTobeAdded.frame.size.height)/2), width: pickerWidth, height: viewTobeAdded.frame.size.height)
        self.view.addSubview(viewTobeAdded)
    }
   
    @IBAction func btnAttachmentClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            var AllowedToView = false
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            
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
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            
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
    

    func CallReviewProjectsListService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.review_project_list_api, parameters: nil) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    self.arTasks.removeAll()
                     self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                    self.lblNoDataFound.text = "No project(s)/sub-project(s) found"
                    self.lblNoDataFound.isHidden = (self.arTasks.count == 0) ? false : true
                    self.tblTasks.reloadData()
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
    
   func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            self.scrBar.resignFirstResponder()
    }
        
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            self.isInSearchMode = false
            self.scrBar.resignFirstResponder()
            self.scrBar.text = ""
            self.lblNoDataFound.text = "No project(s)/sub-project(s) found"
            self.lblNoDataFound.isHidden = (self.arTasks.count == 0) ? false : true
            self.tblTasks.reloadData()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        //if(searchText.replacingOccurrences(of: " ", with: "").count == 0)
        if(searchText.count > 0)
        {
            self.SearchedTasks = self.arTasks.filter({ ($0.ProjectTaskName.lowercased().contains(searchText.lowercased()) || $0.DueDate.lowercased().contains(searchText.lowercased())) })
            self.isInSearchMode = true
            self.lblNoDataFound.text = "No matching result found"
            self.lblNoDataFound.isHidden = (self.SearchedTasks.count == 0) ? false : true
            self.tblTasks.reloadData()
        }
        else
        {
            self.SearchedTasks = self.arTasks
            self.lblNoDataFound.text = "No project(s)/sub-project(s) found"
            self.lblNoDataFound.isHidden = (self.arTasks.count == 0) ? false : true
            self.tblTasks.reloadData()
        }
//        else
//        {
//           self.isInSearchMode = false
//           self.scrBar.resignFirstResponder()
//           self.tblContactList.reloadData()
//        }
    }
    
    func CallUpdatePriorityService()
    {
        self.view.isUserInteractionEnabled = false
        self.view.bringSubviewToFront(self.act_indicator)
        self.act_indicator.startAnimating()
        let objTask = (self.isInSearchMode) ? self.SearchedTasks[self.SelectedIndexForFlag] : self.arTasks[self.SelectedIndexForFlag]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.edit_priority_api, parameters: [EditPriorityParam.keyProjectTaskId: objTask.ProjectTaskId! , EditPriorityParam.keyPriority : self.SelectedFlag]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
             self.vw_Title.isUserInteractionEnabled = true
             self.vw_FlagContainer.removeFromSuperview()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    objTask.ProjectTaskFlag = self.SelectedFlag
                    if(self.isInSearchMode && self.arTasks.map({ $0.ProjectTaskId }).contains(objTask.ProjectTaskId!))
                    {
                            self.arTasks.filter({ $0.ProjectTaskId == objTask.ProjectTaskId! }).forEach({ $0.ProjectTaskFlag = self.SelectedFlag })

                    }
                    self.tblTasks.reloadRows(at: [IndexPath(row: self.SelectedIndexForFlag, section: 0)], with: .none)
                    
                     self.view.makeToast("Flag Updated Successfully.")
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
