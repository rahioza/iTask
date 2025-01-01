//
//  TasksListVC.swift
//  iTask
//
//  Created by Intelli on 2019-11-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class TasksListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate, UIPickerViewDelegate, UIPickerViewDataSource, AddTaskVCDelegate, UIGestureRecognizerDelegate, UITableViewDragDelegate, UITableViewDropDelegate
{
    
    @IBOutlet weak var tblTasks: UITableView!
    @IBOutlet weak var lblProjectName: UILabel!
    @IBOutlet weak var lblMembersName: UILabel!
    @IBOutlet weak var lblPageTitle: UILabel!
    @IBOutlet weak var vw_Title: UIView!
    @IBOutlet weak var scrBar: UISearchBar!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_clearBG: UIView!
    @IBOutlet weak var vw_header: UIView!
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
    @IBOutlet weak var cns_ImgReviewHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_ImgReviewRight: NSLayoutConstraint!
    @IBOutlet weak var cns_ImgReviewLeft: NSLayoutConstraint!
    @IBOutlet weak var imgProjectStatus: UIImageView!
    @IBOutlet var cns_icon_repeat_height: NSLayoutConstraint!
    @IBOutlet var cns_icon_repeat_right: NSLayoutConstraint!
    @IBOutlet var cns_FlagCancelButton_height: NSLayoutConstraint!
    @IBOutlet var vw_FlagContainer: UIView!
    @IBOutlet weak var tblFlags: UITableView!
    @IBOutlet var vw_MembersContainer: UIView!
    @IBOutlet weak var tblMembers: UITableView!
    @IBOutlet var cns_MemberCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_MemberList_height: NSLayoutConstraint!
    @IBOutlet weak var lblNoDataFound: UILabel!
    
    var arTasks : [clsTasks_SubProjectsList] = []
    var PrjId =  0
    var PrjName =  ""
    var SearchedTasks : [clsTasks_SubProjectsList] = []
    var isInSearchMode = false
    var ListFor = "Inbox"
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    let dtpickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 450 : 300)
    //var arReminderOptions : [String] = []
    var OnlyDate = ""
    var OnlyTime = ""
    var TaskIndexForOperations = 0
    var level = 0
    var AllParentProjectIds = ""
    var isCreator = 0
    var SelectedIndex = 0
    var isCurrentProjectDeletion = false
    var status = 1
    var isFromSearch = false
    let child =  StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddTaskVC") as! AddTaskVC
    var topPadding : CGFloat? = 0
    var currentStatus = "OnlyUnCompleted"
    var currentProjectStatus = "OnlyUnCompleted"
    var currentReviewStatus = "Hide"
    var repeatVal = ""
    var SelectedFlag = 1
    var SelectedIndexForFlag = 0
    var SelectedIndexForMembers = 0
    var SelectedIdForHighlight = 0
    var NeedToShowCompletedTask = false
    var NoDataFoundMsg = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //self.dtPicker.minimumDate = Date()
        if #available(iOS 11.0, *)
        {
            let window = UIApplication.shared.keyWindow
            self.topPadding = window?.safeAreaInsets.top
        }
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
              self.cns_SchRptRmndCancelButton_height.constant  = 40
              self.cns_SchTimeCancelButton_height.constant  = 40
              self.cns_SchTimeCancelButtonWithRemove_height.constant = 40
              self.cns_FlagCancelButton_height.constant  = 40
              self.cns_MemberCancelButton_height.constant  = 40
              self.cns_vw_header_height.constant = 56
        }
        
//        self.tblTasks.rowHeight = UITableView.automaticDimension
//        self.tblTasks.estimatedRowHeight = 126
        
        if(self.ListFor == "Inbox")
        {
            if #available(iOS 11.0, *)
            {
                self.tblTasks.dragInteractionEnabled = true
                self.tblTasks.dragDelegate = self
                self.tblTasks.dropDelegate = self
            }
        }
               
        if(self.ListFor == "Inbox" || self.ListFor == "Priority" || self.ListFor == "Tags")
        {
            self.NoDataFoundMsg = "No project(s)/sub-project(s)/task(s) found"
            self.lblPageTitle.text = self.PrjName.uppercased()
            self.vw_Title.isHidden = false
            if(self.ListFor == "Priority")
            {
                self.CallPriorityWiseListService(KeepCurrent: true, changedFor: "")
            }
            else if(self.ListFor == "Tags")
            {             
                self.CallByTagsListService(KeepCurrent: true, changedFor: "")
            }
            else
            {
                self.NoDataFoundMsg = "No task(s) found"
                self.addAddTaskButton()
                if(self.NeedToShowCompletedTask == true )
                {
                    self.CallInboxListService(PassPara : true, KeepCurrent: false)
                }
                else
                {
                    self.CallInboxListService(PassPara : false, KeepCurrent: true)
                }
            }
        }
        else
        {
            self.NoDataFoundMsg = "No sub-project(s)/task(s) found"
            self.addAddTaskButton()
            self.lblProjectName.text = self.PrjName.uppercased()
            self.vw_Title.isHidden = true
            if(self.NeedToShowCompletedTask == true && self.status != 3 && self.status != 4)
            {
                self.CallListTasksAndSubProjectService(PassPara : true, KeepCurrent : false, changedFor: "task")
            }
            else
            {
                self.CallListTasksAndSubProjectService(PassPara : false, KeepCurrent : true, changedFor: "")
            }
        }
        
        self.lblNoDataFound.text = self.NoDataFoundMsg
        self.tblTasks.register(UINib(nibName: "TasksListTblCell", bundle: nil), forCellReuseIdentifier: "TasksListTblCell")
        self.tblTasks.register(UINib(nibName: "TasksPageProjectsListTblCell", bundle: nil), forCellReuseIdentifier: "TasksPageProjectsListTblCell")
        self.tblFlags.register(UINib(nibName: "AddTaskListingTblCell" , bundle: nil), forCellReuseIdentifier: "AddTaskListingTblCell")
        self.tblMembers.register(UINib(nibName: "ContactListingTblCell" , bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
        
        let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

        textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
        textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
        textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
        
        NotificationCenter.default.addObserver(self, selector: #selector(DocumentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDocumentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(CommentCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectNameEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectNameEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectMembersEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectMembersEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(OtherMembersUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyOtherMembersUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(RemovedFromTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(AssignedTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAssignedTask), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskCompleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCompleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectStatusChanged), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(TaskUnCompleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskUnCompleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(EditTaskMembersDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTaskMembersDone), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(UpdateRepeatingProjectDetails), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateRepeatingProjectDetails), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(EditTagsDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyEditTagsDone), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDetailsEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDetailsEdited), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ReorderPerformed), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyReorderPerformed), object: nil)
        
        // Do any additional setup after loading the view.
    }
    
//    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) { }
    
//    func tableView(_ tableView: UITableView, targetIndexPathForMoveFromRowAt sourceIndexPath: IndexPath, toProposedIndexPath proposedDestinationIndexPath: IndexPath) -> IndexPath {
//
//        let taskObjsrc = (self.isInSearchMode) ? self.SearchedTasks[sourceIndexPath.row] : self.arTasks[sourceIndexPath.row]
//
//        let taskObjdst = (self.isInSearchMode) ? self.SearchedTasks[proposedDestinationIndexPath.row] : self.arTasks[proposedDestinationIndexPath.row]
//
//        if(taskObjsrc.ProjectTaskType == "task")
//        {
//            return proposedDestinationIndexPath
//        }
//        else if(taskObjsrc.ProjectTaskType == "project" && taskObjdst.ProjectTaskType == "project")
//        {
//            return proposedDestinationIndexPath
//        }
//        return proposedDestinationIndexPath
//        return sourceIndexPath
//    }

    @available(iOS 11.0, *)
    func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
       
           if(self.isInSearchMode)
           {
                return [UIDragItem]()
           }
        
          let taskObj = self.arTasks[indexPath.row]
          if(taskObj.ProjectTaskStatus == 3 || taskObj.ProjectTaskStatus == 4)
          {
                return [UIDragItem]()
          }
         
//         let itemProvider = NSItemProvider(object: taskObj as! NSItemProviderWriting)
//         let dragItem = UIDragItem(itemProvider: NSItemProvider())
//         dragItem.localObject = taskObj
           session.localContext = taskObj
                
//        if(taskObjdest.ParentId == taskObjsrc.ProjectTaskId)
//        {
//            [cell setSelectionStyle:UITableViewCellSelectionStyleGray];
//            [cell setUserInteractionEnabled:YES];
//        }
                
         return [UIDragItem(itemProvider: NSItemProvider())]
    }
    
        
    @available(iOS 11.0, *)
    func tableView(_ tableView: UITableView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal
    {
        if session.localDragSession != nil  // Drag originated from the same app.
        {
            if(destinationIndexPath == nil || destinationIndexPath!.row > self.arTasks.count)
            {
                  return UITableViewDropProposal(operation: .forbidden)
            }
            else if(destinationIndexPath!.row == self.arTasks.count)
            {
                return UITableViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
            }
            
//            let taskObjdest = self.arTasks[destinationIndexPath!.row]
//            let taskObjsrc = session.localDragSession!.localContext as! clsTasks_SubProjectsList

//            if(taskObjsrc.ProjectTaskType == "project" && taskObjdest.ProjectTaskType == "task")
//            {
//                return UITableViewDropProposal(operation: .forbidden)
//            }
//            else if(taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "project")
//            {
//                if(taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3 || taskObjdest.ProjectTaskStatus == 4)
//                {
//                    return UITableViewDropProposal(operation: .forbidden)
//                }
//            }
//            else if(taskObjsrc.ProjectTaskType == "project" && taskObjdest.ProjectTaskType == "project")
//            {
//                if(taskObjdest.PrarentProjectId == taskObjsrc.ProjectTaskId || taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3 || taskObjdest.ProjectTaskStatus == 4)
//                {
//                    return UITableViewDropProposal(operation: .forbidden)
//                }
//                if(taskObjdest.AllParentIds.count > 0)
//                {
//                    if(taskObjdest.AllParentIds.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
//                    {
//                        return UITableViewDropProposal(operation: .forbidden)
//                    }
//                }
//            }
//            else if(taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "task")
//            {
//
//                if(taskObjdest.PrarentProjectId == taskObjsrc.ProjectTaskId || taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3)
//                {
//                    return UITableViewDropProposal(operation: .forbidden)
//                }
//                if(taskObjdest.AllParentIds.count > 0)
//                {
//                    if(taskObjdest.AllParentIds.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
//                    {
//                        return UITableViewDropProposal(operation: .forbidden)
//                    }
//                }
//                if(taskObjdest.ProjectTaskLevel + 1 + taskObjsrc.MaxChildLevel > 4)
//                {
//                    return UITableViewDropProposal(operation: .forbidden)
//                }
//            }
            return UITableViewDropProposal(operation: .move, intent: .automatic)
            
        }
        return UITableViewDropProposal(operation: .cancel, intent: .unspecified)
        
    }

    @available(iOS 11.0, *)
    func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator)
    {
         let items = coordinator.items
         for item in items
         {
                guard let sourceIndexPath = item.sourceIndexPath
                else { return }
//            if(coordinator.destinationIndexPath!.row == self.arTasks.count)
//            {
//                return
//            }
            let taskObjsrc = self.arTasks[sourceIndexPath.row]
            let taskObjdest = self.arTasks[coordinator.destinationIndexPath!.row]
            var parnt_id = 0
            if(coordinator.proposal.intent == .insertAtDestinationIndexPath)
            {
                print("self prj id is \(self.PrjId) :: Dest parentID is \(coordinator.destinationIndexPath!.row) :: Src parentID is \(sourceIndexPath.row) :: Dest level is \(taskObjdest.ProjectTaskLevel!) :: Src level is \(taskObjsrc.ProjectTaskLevel!)")
                if((taskObjsrc.PrarentProjectId == taskObjdest.PrarentProjectId))
                    //&& (taskObjsrc.ProjectTaskLevel == taskObjdest.ProjectTaskLevel))
                    //&& (taskObjsrc.ProjectTaskType == taskObjdest.ProjectTaskType))
                {
                    if(sourceIndexPath.row == coordinator.destinationIndexPath!.row)
                    {
                        
                    }
                    else
                    {
                        print("================= DO REORDERING HERE ==================")
                        
                        self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: taskObjsrc.PrarentProjectId, Option: "", Order : taskObjdest.Order, calledFor: "Reorder")
                    }
                }
                else
                {
                    parnt_id = taskObjdest.PrarentProjectId
                    var destType = "project"
                    var membrs = ""
                    var order = 1
                    var stus = self.status
                    var all_prnt = ""
                    var actual_lvl = 1
                    if(coordinator.destinationIndexPath!.row < sourceIndexPath.row)
                    {
                        order = taskObjdest.Order
                    }
                    else if(coordinator.destinationIndexPath!.row > sourceIndexPath.row)
                    {
                        order = taskObjdest.Order + 1
                    }
                    
                    if(parnt_id != self.PrjId)
                    {
                        let parntIndx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: parnt_id)
                        let taskObjActualDest = self.arTasks[parntIndx!]
                        destType = taskObjActualDest.ProjectTaskType
                        membrs = taskObjActualDest.MemberEmails
                        stus = taskObjActualDest.ProjectTaskStatus
                        all_prnt = taskObjActualDest.AllParentIds
                        actual_lvl = taskObjActualDest.ProjectTaskLevel
                    }
                    
                    if((taskObjsrc.ProjectTaskType == "project" && destType == "project"))
                    {
                        if(taskObjsrc.PrarentProjectId == parnt_id || stus == 3 || stus == 4)
                        {
                            return
                        }
                        else if(parnt_id != self.PrjId && parnt_id == taskObjsrc.ProjectTaskId)
                        {
                            return
                        }
                        else if(parnt_id != self.PrjId && all_prnt.count > 0)
                        {
                            if(all_prnt.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
                            {
                                return
                            }
                        }
                        
                        self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "", Order : order, calledFor: "Move")
                    }
                    else if((taskObjsrc.ProjectTaskType == "task" && destType == "task") || (taskObjsrc.ProjectTaskType == "task" && destType == "project"))
                    {
                       
                        if(taskObjsrc.ProjectTaskType == "task" && destType == "project")
                        {
                            if(taskObjsrc.PrarentProjectId == parnt_id || stus == 3 || stus == 4)
                            {
                                return
                            }
                        }
                        else if(taskObjsrc.ProjectTaskType == "task" && destType == "task")
                        {
                            if(taskObjsrc.PrarentProjectId == parnt_id || stus == 3)
                            {
                                return
                            }
                            else if(parnt_id != self.PrjId && parnt_id == taskObjsrc.ProjectTaskId)
                            {
                                return
                            }
                            else if(parnt_id != self.PrjId && all_prnt.count > 0)
                            {
                                if(all_prnt.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
                                {
                                    return
                                }
                            }
                            if(actual_lvl + 1 + taskObjsrc.MaxChildLevel > 4)
                            {
                                return
                            }
                        }
                                               
                        let destMembers = membrs.split(separator: ",").map({ String($0)})
                        let srcMembers = taskObjsrc.MemberEmails.split(separator: ",").map({ String($0)})
                        //membrs == ""
                        if(parnt_id == self.PrjId || srcMembers.allSatisfy(destMembers.contains))
                        {
                            self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "", Order : order, calledFor: "Move")
                        }
                        else
                        {
                            let alert = UIAlertController(title: "", message: "This \(destType) does not include all the members of the \(taskObjsrc.ProjectTaskType!)  \"\(taskObjsrc.ProjectTaskName!)\".", preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: "Add members to this \(destType)", style: .default, handler: { (action) in
                                 print("Add Members")
                                self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "parent_member", Order : order, calledFor: "Move")
                               
                            }))
                            alert.addAction(UIAlertAction(title: "Stop moving into this \(destType)", style: .default, handler: { (action) in
                                print("Stop Moving")
                            }))
                            
                            alert.addAction(UIAlertAction(title: "Remove members from the dragged \(destType)", style: .default, handler: { (action) in
                                print("Remove Members")
                                self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "remove_member", Order : order, calledFor: "Move")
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
                    
                }
            }
            else if(coordinator.proposal.intent == .insertIntoDestinationIndexPath)
            {
                parnt_id = taskObjdest.ProjectTaskId
                if((taskObjsrc.ProjectTaskType == "project" && taskObjdest.ProjectTaskType == "project"))
                {
                    
                       if(taskObjdest.PrarentProjectId == taskObjsrc.ProjectTaskId || taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3 || taskObjdest.ProjectTaskStatus == 4)
                       {
                           return
                       }
                       else if(taskObjdest.AllParentIds.count > 0)
                       {
                           if(taskObjdest.AllParentIds.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
                           {
                               return
                           }
                       }
                               
                     self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "", Order : 0, calledFor: "Move")
                }
                else if((taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "task") || (taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "project"))
                {
                 
                    if(taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "project")
                    {
                        if(taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3 || taskObjdest.ProjectTaskStatus == 4)
                        {
                            return
                        }
                    }
                    else if(taskObjsrc.ProjectTaskType == "task" && taskObjdest.ProjectTaskType == "task")
                    {
                        if(taskObjdest.PrarentProjectId == taskObjsrc.ProjectTaskId || taskObjsrc.PrarentProjectId == taskObjdest.ProjectTaskId || taskObjdest.ProjectTaskStatus == 3)
                        {
                            return
                        }
                        else if(taskObjdest.AllParentIds.count > 0)
                        {
                            if(taskObjdest.AllParentIds.split(separator: ",").map({ Int(String($0)) }).contains(taskObjsrc.ProjectTaskId))
                            {
                                return
                            }
                        }
                        if(taskObjdest.ProjectTaskLevel + 1 + taskObjsrc.MaxChildLevel > 4)
                        {
                            return
                        }
                    }
                    
                    let destMembers = taskObjdest.MemberEmails.split(separator: ",").map({ String($0)})
                    let srcMembers = taskObjsrc.MemberEmails.split(separator: ",").map({ String($0)})
                    if(srcMembers.allSatisfy(destMembers.contains))
                    {
                        self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "", Order : 0, calledFor: "Move")
                    }
                    else
                    {
                        let alert = UIAlertController(title: "", message: "This \(taskObjdest.ProjectTaskType!) does not include all the members of the \(taskObjsrc.ProjectTaskType!)  \"\(taskObjsrc.ProjectTaskName!)\".", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "Add members to this \(taskObjdest.ProjectTaskType!)", style: .default, handler: { (action) in
                             print("Add Members")
                            self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "parent_member", Order : 0, calledFor: "Move")
                           
                        }))
                        alert.addAction(UIAlertAction(title: "Stop moving into this \(taskObjdest.ProjectTaskType!)", style: .default, handler: { (action) in
                            print("Stop Moving")
                        }))
                        
                        alert.addAction(UIAlertAction(title: "Remove members from the dragged \(taskObjsrc.ProjectTaskType!)", style: .default, handler: { (action) in
                            print("Remove Members")
                            self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: parnt_id, Option: "remove_member", Order : 0, calledFor: "Move")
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
            }
        }
    }
    
    @available(iOS 11.0, *)
    func tableView(_ tableView: UITableView, dropSessionDidEnd session: UIDropSession) {
        if(session.location(in: self.tblTasks).y - self.tblTasks.contentOffset.y < 0)
            {
                let taskObjsrc = session.localDragSession!.localContext as! clsTasks_SubProjectsList
                if(taskObjsrc.ProjectTaskType == "task")
                {
                   if(taskObjsrc.PrarentProjectId == self.PrjId)
                   {
                       
                   }
                   else
                   {
                        print("=============== here insert at index 0 \(taskObjsrc.ProjectTaskName!) =================")
                        self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: self.PrjId, Option: "", Order : 0, calledFor: "Move")
                   }
                }
                else if(taskObjsrc.ProjectTaskType == "project")
                {
                    if(taskObjsrc.ProjectTaskLevel == self.level + 1)
                    {
                        
                    }
                    else
                    {
                         print("=============== here insert at index 0 \(taskObjsrc.ProjectTaskName!) =================")
                        self.CallMoveTaskService(project_task_id: taskObjsrc.ProjectTaskId, parent_id: self.PrjId, Option: "", Order : 0, calledFor: "Move")
                    }
                }
            }
    }
    
//    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
//        return (tableView.isEditing == true) ? true : false
//    }

//    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
//        print("source index is \(sourceIndexPath.row) -  \(self.arTasks[sourceIndexPath.row].ProjectTaskName!) and destination index is \(destinationIndexPath.row) -  \(self.arTasks[destinationIndexPath.row].ProjectTaskName!)")
//    }

    
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    
    func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool {
        return false
    }

    
    @IBAction func ClickedOnBg(_ sender: UIPanGestureRecognizer)
    {
        if(self.view.subviews.contains(child.vw_AddTaskDataSelection))
        {
            child.removeAddTaskListingView()
        }
        else if(self.view.subviews.contains(child.vw_containerAddTask))
        {
            child.hideAddTaskView()
        }
    }
    
    @objc func handlePan(recognizer: UIPanGestureRecognizer)
    {
        let translation = recognizer.translation(in: self.view)
        
        let newX = recognizer.view!.center.x + translation.x
        let newY = recognizer.view!.center.y + translation.y
        let senderWidth = recognizer.view!.bounds.width / 2
        let senderHight = recognizer.view!.bounds.height / 2

        if newX <= senderWidth
        {
            recognizer.view!.center = CGPoint(x: senderWidth, y: recognizer.view!.center.y + translation.y)
        }
        else if newX >= self.view.bounds.maxX - senderWidth
        {
            recognizer.view!.center = CGPoint(x: self.view.bounds.maxX - senderWidth, y: recognizer.view!.center.y + translation.y)
        }
        if newY <= senderHight + 40 + self.topPadding!
        {
            recognizer.view!.center = CGPoint(x: recognizer.view!.center.x + translation.x, y: senderHight + 40 + self.topPadding!)
        }
        else if newY >= self.view.bounds.maxY - senderHight
        {
            recognizer.view!.center = CGPoint(x: recognizer.view!.center.x + translation.x, y: self.view.bounds.maxY - senderHight)
        }
        else
        {
            recognizer.view!.center = CGPoint(x: recognizer.view!.center.x + translation.x, y: recognizer.view!.center.y + translation.y)
        }
        
//        if let view = recognizer.view {
//            let point = CGPoint(x: view.center.x + translation.x, y: view.center.y + translation.y)
//            //let pt = recognizer.location(in: self.view)
//            //if (point.x > 15 && point.x < self.view.frame.size.width - 40 && point.y < self.view.frame.size.height - 40 && point.y > 70)
//            if (point.x - 25 > 15 && point.x + 25 < self.view.frame.size.width - 40 && point.y + 25 < self.view.frame.size.height - 40 && point.y - 25 > 70)
//            {
//                view.center = point
//            }
//        }
        recognizer.setTranslation(CGPoint.zero, in: self.view)
    }
       
    func setInteractionAndBg(val : Bool, ApplyOnBaseView : Bool)
    {
        self.vw_header.isUserInteractionEnabled = val
        self.vw_Title.isUserInteractionEnabled = val
        self.vw_clearBG.isHidden = val
        
        if(ApplyOnBaseView == true)
        {
            self.view.isUserInteractionEnabled = true
        }
    }
    
    func ShowHideActivityIndicator(type : String)
    {
        if(type == "show")
        {
            self.view.bringSubviewToFront(self.act_indicator)
            self.act_indicator.startAnimating()
        }
        else
        {
            self.act_indicator.stopAnimating()
        }
        
    }
    
    func SetUserInteractionOfView(val : Bool)
    {
        self.view.isUserInteractionEnabled = val
    }
    
    func NewTaskAddedSuccessfully(PrjId : Int) {
        if(self.PrjId == PrjId)
        {
            self.ReloadListOnCompleteUncomplete()
        }
        
        if(self.ListFor == "Projects" && self.status != 3 && self.status != 4 && AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.map({ $0.ProjectId }).contains(self.PrjId))
        {
           child.selectProjectByDefault(ProjectName: self.PrjName, ProjectId: self.PrjId)
        }
    }
    
    func addAddTaskButton()
    {
        //addChild(child)
        //child.view.translatesAutoresizingMaskIntoConstraints = false
        child.view.frame = CGRect(x: UIScreen.main.bounds.size.width - (75), y: UIScreen.main.bounds.size.height - (75), width: 50, height: 50)
        // set the `frame` or `constraints` such that it is in the correct place, perhaps animating it into place
        child.delegate = self        
        child.willMove(toParent: self)
        self.view.addSubview(child.view)
        self.addChild(child)
        child.didMove(toParent: self)
        if(self.ListFor == "Projects" && self.status != 3 && self.status != 4 && AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.map({ $0.ProjectId }).contains(self.PrjId))
        {
            child.selectProjectByDefault(ProjectName: self.PrjName, ProjectId: self.PrjId)
        }
        
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(ClickedOnBg(_:)))
        tap.delegate = self
        self.vw_clearBG.isUserInteractionEnabled = true
        self.vw_clearBG.addGestureRecognizer(tap)
        
        let pan = UIPanGestureRecognizer.init(target: self, action: #selector(handlePan(recognizer:)))
        pan.delegate = self
        child.view.addGestureRecognizer(pan)
        
//        view.addSubview(child.view)
//        child.didMove(toParent: self)
    }
    
    @objc func ProjectStatusChanged(notification : NSNotification)
    {
        if(self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            self.status = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int)!
            
            if(self.status == 3 || self.status == 4 || self.status == 5)
            {
                self.imgProjectStatus.image = (self.status == 3) ? UIImage(named: "icon_show_complete") : ( (self.status == 4) ? UIImage(named: "icon_show_review") : UIImage(named: "icon_show_onhold"))
                self.cns_ImgReviewHeight.constant = 18
                self.cns_ImgReviewRight.constant = 5
                self.cns_ImgReviewLeft.constant = 15
            }
            else
            {
                self.cns_ImgReviewHeight.constant = 0
                self.cns_ImgReviewRight.constant = 2
                self.cns_ImgReviewLeft.constant = 13
            }
            
            if(self.status == 3 || self.status == 4)
            {
                self.currentStatus = "All"
                self.currentProjectStatus = "All"
                self.currentReviewStatus = "Show"
                self.removeCurrentSelectedProject()
            }
            else
            {
                self.currentStatus = "OnlyUnCompleted"
                self.currentProjectStatus = "OnlyUnCompleted"
                self.currentReviewStatus = "Hide"
            }
            
            self.ReloadListOnCompleteUncomplete()
        }
        
        var PrntAr : [Int] = []
        PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
        {
            PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
      
        if(PrntAr.contains(self.PrjId))
        {
            self.ReloadListOnCompleteUncomplete()
        }
        
//        var matchedIndx : [Int] = []
//        if(self.isInSearchMode)
//        {
//            matchedIndx = self.SearchedTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
//            if(matchedIndx.count > 0)
//            {
//                self.SearchedTasks[matchedIndx[0]].ProjectTaskStatus = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int)
//                if(notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int == 3)
//                {
//                    if(self.currentProjectStatus == "OnlyUnCompleted")
//                    {
//                        self.SearchedTasks.remove(at: matchedIndx[0])
//                        self.tblTasks.deleteRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                    }
//                    else
//                    {
//                        self.SearchedTasks[matchedIndx[0]].IsOverdue = 0
//                        self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                    }
//                }
//                else
//                {
//                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                }
//            }
//        }
//
//        matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
//        if(matchedIndx.count > 0)
//        {
//            self.arTasks[matchedIndx[0]].ProjectTaskStatus = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int)
//            if(notification.userInfo![PushNotificationKeysConstant.keyStatus] as? Int == 3)
//            {
//                if(self.currentProjectStatus == "OnlyUnCompleted")
//                {
//                    self.arTasks.remove(at: matchedIndx[0])
//                    if(!self.isInSearchMode)
//                    {
//                        self.tblTasks.deleteRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                    }
//                }
//                else
//                {
//                    self.arTasks[matchedIndx[0]].IsOverdue = 0
//                    if(!self.isInSearchMode)
//                    {
//                        self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                    }
//                }
//            }
//            else
//            {
//                if(!self.isInSearchMode)
//                {
//                    self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)] , with: .none)
//                }
//            }
//        }
    }
    
    @objc func ReorderPerformed(notification : NSNotification)
    {
        if(self.ListFor == "Inbox" || self.ListFor == "Projects")
        {
            var PrntAr : [Int] = []
            PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int)!)
            if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
            {
                PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
            }

            if(PrntAr.contains(self.PrjId))
            {
                self.ReloadListOnCompleteUncomplete()
            }
        }
    }
    
    @objc func TaskUnCompleted(notification : NSNotification)
    {
       // let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
        //if(matchedIndx.count > 0)
                
        var PrntAr : [Int] = []
        PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
        {
            PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
        
        if(PrntAr.contains(self.PrjId))
        {
            self.ReloadListOnCompleteUncomplete()
        }
                  
//        for chId in PrntAr
//        {
//            if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
//            {
//                 self.ReloadListOnCompleteUncomplete()
//                  break;
//            }
//        }
        
    }
    
    @objc func TaskCompleted(notification : NSNotification)
    {
        //let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
        
        var PrntAr : [Int] = []
        PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
        {
            PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
       
        if(PrntAr.contains(self.PrjId))
        {
            self.ReloadListOnCompleteUncomplete()
        }
    }
    
    func ReloadListOnCompleteUncomplete()
    {
         if(self.ListFor == "Inbox")
         {
              self.CallInboxListService(PassPara : true, KeepCurrent: true)
         }
         else if(self.ListFor == "Priority")
         {
            self.CallPriorityWiseListService(KeepCurrent: true, changedFor: "")
         }
         else if(self.ListFor == "Tags")
         {
            self.CallByTagsListService(KeepCurrent: true, changedFor: "")
         }
         else if(self.ListFor == "Projects")
         {
              self.CallListTasksAndSubProjectService(PassPara : true, KeepCurrent :true, changedFor: "")
         }
    }
    
    @objc func AssignedTask(notification : NSNotification)
    {
//        var found = false
//        var matchedIndx : [Int] = []
//        if(self.isInSearchMode)
//        {
//            matchedIndx = self.SearchedTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
//            if(matchedIndx.count > 0)
//            {
//                found = true
//                self.SearchedTasks[matchedIndx[0]].IsTaskAssignedToMe = 1
//                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
//            }
//        }
//
//        matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int}).map({ $0.offset })
//        if(matchedIndx.count > 0)
//        {
//            found = true
//            self.arTasks[matchedIndx[0]].IsTaskAssignedToMe = 1
//            if(!self.isInSearchMode)
//            {
//                self.tblTasks.reloadRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
//            }
//        }
        
        print("user info here is ======== \(notification.userInfo!)")
        var PrntAr : [Int] = []
        if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeTask)
        {
            PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as? Int)!)
        }
        else if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject)
        {
            PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int)!)
        }
        if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
        {
            PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
         
        print("prnt Ar is ======== \(PrntAr) and self.PrjID is ========\(self.PrjId)")
        if(PrntAr.contains(self.PrjId))
        {
            self.ReloadListOnCompleteUncomplete()
        }
        
//        if(found == false)
//        {
//            if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeTask && self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyId] as! Int)
//            {
//                self.ReloadListOnCompleteUncomplete()
//            }
//            else if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject && self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyParentId] as! Int)
//            {
//                self.ReloadListOnCompleteUncomplete()
//            }
//        }
    }
    
    @objc func RemovedFromTask(notification : NSNotification)
    {
//       var matchedIndx : [Int] = []
//       if(self.isInSearchMode)
//       {
//           matchedIndx = self.SearchedTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
//           if(matchedIndx.count > 0)
//           {
//            self.SearchedTasks.remove(at: matchedIndx[0])
//            //[matchedIndx[0]].IsTaskAssignedToMe = 0
//               self.tblTasks.deleteRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
//           }
//       }
//
//       matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int}).map({ $0.offset })
//       if(matchedIndx.count > 0)
//       {
//        self.arTasks.remove(at: matchedIndx[0])
//        //[matchedIndx[0]].IsTaskAssignedToMe =  0
//           if(!self.isInSearchMode)
//           {
//               self.tblTasks.deleteRows(at: [IndexPath(row: matchedIndx[0], section: 0)], with: .none)
//           }
//       }
        
       var PrntAr : [Int] = []
       PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
       if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
       {
           PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
       }
        
       for chId in PrntAr
       {
           if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
           {
                 self.ReloadListOnCompleteUncomplete()
                 break;
           }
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
        
        if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == PushNotificationKeysConstant.keySubTypeProject && self.PrjId  == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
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
            if(ChildAr!.contains(self.PrjId))
            {
                if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeDelete)
                {
                    AppDelegate.sharedDelegate().window?.makeToast("The \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\" is deleted.")
                }
                else if(notification.userInfo![PushNotificationKeysConstant.keyType] as! String == PushNotificationKeysConstant.keyTypeRemove)
                {
                    AppDelegate.sharedDelegate().window?.makeToast("You are removed from the \(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String) \"\(notification.userInfo![PushNotificationKeysConstant.keyName] as! String)\".")
                }
                self.navigationController?.popToRootViewController(animated: false)
            }
        }
        
        var PrntAr : [Int] = []
        PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
        if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != nil && notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
        {
            PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
        }
         
        for chId in PrntAr
        {
            if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
            {
                  self.ReloadListOnCompleteUncomplete()
                  break;
            }
        }
    }
    
    @objc func ProjectNameEdited(notification : NSNotification)
    {
        if(self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            self.lblProjectName.text = (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)!.uppercased()
        }
        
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

    @objc func ProjectMembersEdited(notification : NSNotification)
    {
        if(self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            self.lblMembersName.text = notification.userInfo![PushNotificationKeysConstant.keyMembers] as? String
        }
    }
    
    @objc func OtherMembersUpdated(notification : NSNotification)
    {
        if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "project" && self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
        {
            self.lblMembersName.text = (notification.userInfo![PushNotificationKeysConstant.keyMembers] as? [String])!.joined(separator: ",")
        }
        else
        {
            var PrntAr : [Int] = []
            if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "task")
            {
                PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)!)
            }
            else if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "project")
            {
                PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!)
            }
            if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
            {
                    PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
            }
                      
            for chId in PrntAr
            {
                if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
                {
                    self.ReloadListOnCompleteUncomplete()
                    break;
                }
            }

            
        }
    }
    
    @objc func ProjectTaskDetailsEdited(notification : NSNotification)
    {
        if(self.PrjId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
        {
            self.ReloadListOnCompleteUncomplete()
            let abcd = ((notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsTasks_SubProjectsList)!)
            self.PrjName = abcd.ProjectTaskName
            self.lblProjectName.text = self.PrjName.uppercased()
        }
        else
        {
            var PrntAr : [Int] = []
            PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)!)
            if(notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String != "")
            {
                PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
            }
            if(notification.userInfo![PushNotificationKeysConstant.keyIsParentChanged] as? Int == 1)
            {
                PrntAr.append((notification.userInfo![PushNotificationKeysConstant.keyNewParentId] as? Int)!)
                if(notification.userInfo![PushNotificationKeysConstant.keyNewAllParentIds] as? String != "")
                {
                    PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyNewAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
                }
            }
            if(PrntAr.contains(self.PrjId))
            {
                 self.ReloadListOnCompleteUncomplete()
            }
            
//            for chId in PrntAr
//            {
//                if(self.arTasks.map({ $0.ProjectTaskId }).contains(chId))
//                {
//                     self.ReloadListOnCompleteUncomplete()
//                     break;
//                }
//            }
        }
    }
    
    @objc func TaskDetailsEdited(notification : NSNotification)
    {
        
        let objTask = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsProjectTask
               
         if(self.isInSearchMode)
         {
             if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
             {
                 let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
                var UpdateDetails = false
                
                if(self.ListFor == "Projects" || self.ListFor == "Inbox")
                {
                    if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
                    {
                        self.ReloadListOnCompleteUncomplete()
                        ////// REFRESH CHANGE
//                        self.SearchedTasks.remove(at: idx!)
//                        self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                        ////// REFRESH CHANGE
                    }
                    else
                    {
                        UpdateDetails = true
                    }
                }
                else if(self.ListFor == "Priority")
                {
                    if(objTask?.Flag != self.PrjId)
                    {
                       self.SearchedTasks.remove(at: idx!)
                       self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                    }
                    else
                    {
                       UpdateDetails = true
                    }
                }
                
                if(UpdateDetails == true)
                {
                     self.SearchedTasks[idx!].ProjectTaskName = objTask?.ProjectTaskName
                     self.SearchedTasks[idx!].ProjectTaskFlag = objTask?.Flag
                     self.SearchedTasks[idx!].TagsName = objTask?.TagsName
                     self.SearchedTasks[idx!].Reminder = objTask?.Reminder
                     self.SearchedTasks[idx!].DueDate = objTask?.DueDate
                     self.SearchedTasks[idx!].OriginalDueDate =  notification.userInfo![TasksSubProjectsListKeys.OriginalDueDate] as? String
                     self.SearchedTasks[idx!].OriginalDueDateTime = notification.userInfo![TasksSubProjectsListKeys.OriginalDueDateTime] as? String
                    self.SearchedTasks[idx!].PrarentProjectId = objTask?.ParentId
                    self.SearchedTasks[idx!].ProjectName = objTask?.ParentProjectName
                    self.SearchedTasks[idx!].ProjectColor = objTask?.Color
                    self.SearchedTasks[idx!].Repeat = objTask?.Repeat
                    self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                }
             }
         }

         if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
         {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
            var UpdateDetails = false
            
            if(self.ListFor == "Projects" || self.ListFor == "Inbox")
            {
                if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
                {
                    if(!isInSearchMode || (self.isInSearchMode &&  !self.SearchedTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId)))
                    {
                        self.ReloadListOnCompleteUncomplete()
                    }
//                    self.arTasks.remove(at: idx!)
//                    if(!self.isInSearchMode)
//                    {
//                         self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                    }
                }
                else
                {
                    UpdateDetails = true
                }
            }
            else if(self.ListFor == "Priority")
            {
                if(objTask?.Flag != self.PrjId)
                {
                   self.arTasks.remove(at: idx!)
                   if(!self.isInSearchMode)
                   {
                        self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                   }
                }
                else
                {
                   UpdateDetails = true
                }
            }
            
             if(UpdateDetails == true)
             {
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
                 self.arTasks[idx!].Repeat = objTask?.Repeat
                 if(!self.isInSearchMode)
                 {
                     self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                 }
             }
         }
      
    }
    
    @objc func EditTagsDone(notification : NSNotification)
    {
        let EditedTgName = notification.userInfo!["Custom"] as? String
        if(self.isInSearchMode)
        {
            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
            {
                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
                if(self.ListFor == "Tags" && !(EditedTgName?.contains(self.PrjName))!)
                {
                    self.SearchedTasks.remove(at: idx!)
                    self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                }
                else
                {
                    self.SearchedTasks[idx!].TagsName = (notification.userInfo!["Custom"] as? String)
                    self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                }
            }
        }

        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
        {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
            if(self.ListFor == "Tags" && !(EditedTgName?.contains(self.PrjName))!)
            {
                self.arTasks.remove(at: idx!)
                if(!self.isInSearchMode)
                {
                    self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                }
            }
            else
            {
                self.arTasks[idx!].TagsName = (notification.userInfo!["Custom"] as? String)
                if(!self.isInSearchMode)
                {
                    self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                }
            }
        }
    }
    
    @objc func EditTaskMembersDone(notification : NSNotification)
    {
       if(self.isInSearchMode)
       {
           if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
           {
               let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
               self.SearchedTasks[idx!].MemberNames = (notification.userInfo!["MemberNames"] as? String)
               self.SearchedTasks[idx!].MemberEmails = (notification.userInfo!["MemberEmails"] as? String)
               self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
           }
       }

       if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int))
       {
           let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
           self.arTasks[idx!].MemberNames = (notification.userInfo!["MemberNames"] as? String)
           self.arTasks[idx!].MemberEmails = (notification.userInfo!["MemberEmails"] as? String)
           if(!self.isInSearchMode)
           {
               self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
           }
       }
    }
    
    @objc func ProjectDetailsEdited(notification : NSNotification)
    {
         let objTask = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as? clsProjectTask
        
        if(self.PrjId == objTask?.ProjectTaskId)
        {
            self.repeatVal = objTask!.Repeat
            if(self.repeatVal == "" || self.repeatVal == "Never")
            {
                self.cns_icon_repeat_right.constant = 0
                self.cns_icon_repeat_height.constant = 0
            }
            else
            {
                self.cns_icon_repeat_right.constant = 5
                self.cns_icon_repeat_height.constant = 15
            }
        }
        
         if(self.isInSearchMode)
         {
            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
            {
                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
               var UpdateDetails = false
               
               if(self.ListFor == "Projects")
               {
                   if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
                   {
                        self.ReloadListOnCompleteUncomplete()
                        ////// REFRESH CHANGE
//                       self.SearchedTasks.remove(at: idx!)
//                       self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                        ////// REFRESH CHANGE
                   }
                   else
                   {
                       UpdateDetails = true
                   }
               }
               else if(self.ListFor == "Priority")
               {
                   if(objTask?.Flag != self.PrjId)
                   {
                      self.SearchedTasks.remove(at: idx!)
                      self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                   }
                   else
                   {
                      UpdateDetails = true
                   }
               }
               
               if(UpdateDetails == true)
               {
                   self.SearchedTasks[idx!].ProjectTaskFlag = objTask?.Flag
                   self.SearchedTasks[idx!].TagsName = objTask?.TagsName
                   self.SearchedTasks[idx!].DueDate = objTask?.DueDate
                   self.SearchedTasks[idx!].PrarentProjectId = objTask?.ParentId
                   self.SearchedTasks[idx!].Repeat = objTask?.Repeat
                   self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
               }
            }
         }
        
         
         if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId))
         {
            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: objTask?.ProjectTaskId)
            var UpdateDetails = false
            
            if(self.ListFor == "Projects")
            {
                if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? Int != objTask?.ParentId)
                {
                    if(!isInSearchMode || (self.isInSearchMode &&  !self.SearchedTasks.map({ $0.ProjectTaskId }).contains(objTask?.ProjectTaskId)))
                    {
                        self.ReloadListOnCompleteUncomplete()
                    }
//                    self.arTasks.remove(at: idx!)
//                    if(!self.isInSearchMode)
//                    {
//                         self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
//                    }
                }
                else
                {
                    UpdateDetails = true
                }
            }
            else if(self.ListFor == "Priority")
            {
                if(objTask?.Flag != self.PrjId)
                {
                   self.arTasks.remove(at: idx!)
                   if(!self.isInSearchMode)
                   {
                        self.tblTasks.deleteRows(at: [IndexPath(row: idx!, section: 0)], with: .none)
                   }
                }
                else
                {
                   UpdateDetails = true
                }
            }
            
             if(UpdateDetails == true)
             {
                 self.arTasks[idx!].ProjectTaskFlag = objTask?.Flag
                 self.arTasks[idx!].TagsName = objTask?.TagsName
                 self.arTasks[idx!].DueDate = objTask?.DueDate
                 self.arTasks[idx!].PrarentProjectId = objTask?.ParentId
                 self.arTasks[idx!].Repeat = objTask?.Repeat
                 if(!self.isInSearchMode)
                 {
                     self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
                 }
             }
         }
        
    }
    
    @objc func UpdateRepeatingProjectDetails(notification : NSNotification)
    {
        if(notification.userInfo![PushNotificationKeysConstant.keyParentId] as? String != "")
        {
           var PrntAr : [Int] = []
           PrntAr.append(contentsOf:  (notification.userInfo![PushNotificationKeysConstant.keyAllParentIds] as? String)?.split(separator: ",").map({ Int($0)}) as! [Int])
           
           if(PrntAr.contains(self.PrjId))
           {
               self.ReloadListOnCompleteUncomplete()
           }
        }
        
//        if(self.isInSearchMode)
//        {
//            if(self.SearchedTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
//            {
//                let idx = self.SearchedTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
//                if(notification.userInfo!["OnlyDueDate"] != nil)
//                {
//                    self.SearchedTasks[idx!].DueDate = notification.userInfo!["OnlyDueDate"] as? String
//                }
//                else
//                {
//                    self.SearchedTasks[idx!] = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as! clsTasks_SubProjectsList
//                }
//                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//            }
//        }
//
//        if(self.arTasks.map({ $0.ProjectTaskId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
//        {
//            let idx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
//            if(notification.userInfo!["OnlyDueDate"] != nil)
//            {
//                self.arTasks[idx!].DueDate = notification.userInfo!["OnlyDueDate"] as? String
//            }
//            else
//            {
//                self.arTasks[idx!] = notification.userInfo![PushNotificationKeysConstant.keyTaskDetails] as! clsTasks_SubProjectsList
//            }
//            if(!self.isInSearchMode)
//            {
//                self.tblTasks.reloadRows(at: [IndexPath(row: idx!, section: 0)] , with: .none)
//            }
//        }
    }
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblFlags)
        {
            return AppDelegate.sharedDelegate().arFlagged.count
        }
        else if(tableView == self.tblMembers)
        {
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.SelectedIndexForMembers] : self.arTasks[self.SelectedIndexForMembers]
            return taskObj.MemberNames!.split(separator: ",").map(String.init).count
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
        else if(tableView == self.tblMembers)
        {
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.SelectedIndexForMembers] : self.arTasks[self.SelectedIndexForMembers]
            let cell = tableView.dequeueReusableCell(withIdentifier: "ContactListingTblCell", for: indexPath) as! ContactListingTblCell
            cell.selectionStyle = .none
            cell.lblTitle.text = taskObj.MemberNames!.split(separator: ",").map(String.init)[indexPath.row]
            cell.vw_seperator.isHidden = true
            return cell
        }
        
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
        
        if(taskObj.ProjectTaskType == "task")
        {
                let cell = tableView.dequeueReusableCell(withIdentifier: "TasksListTblCell", for: indexPath) as! TasksListTblCell
                cell.selectionStyle = .none
            
                if(taskObj.ProjectTaskId == self.SelectedIdForHighlight)
                {
                    cell.contentView.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
                }
                else
                {
                    cell.contentView.backgroundColor = UIColor.clear
                }
                
                if((self.ListFor == "Inbox" || self.ListFor == "Projects") && !self.isInSearchMode)
                {
                    if(taskObj.ProjectTaskLevel + (taskObj.BaseParentLevel - self.level) == 1)
                    {
                        cell.cns_Select_icon_left.constant = 10
                    }
                    else
                    {
                        let diff = (taskObj.ProjectTaskLevel + (taskObj.BaseParentLevel - self.level) - 1)
                        cell.cns_Select_icon_left.constant = CGFloat((25 * diff)) + 10
                    }
            
                    if(taskObj.ChildProjects.count > 0)
                    {
                        if(taskObj.ExpandedStatus == 0)
                        {
                            cell.btnRightArrow.isHidden = false
                            cell.btnDownArrow.isHidden = true
                        }
                        else
                        {
                            cell.btnRightArrow.isHidden = true
                            cell.btnDownArrow.isHidden = false
                        }
                    }
                    else
                    {
                        cell.btnRightArrow.isHidden = true
                        cell.btnDownArrow.isHidden = true
                    }
            
                    cell.btnDownArrow.tag = indexPath.row
                    cell.btnRightArrow.tag = indexPath.row
                    cell.btnRightArrow.addTarget(self, action: #selector(ExpandTaskProject), for: .touchUpInside)
                    cell.btnDownArrow.addTarget(self, action: #selector(CollapseTaskProject), for: .touchUpInside)
                }
            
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
            
                cell.btnMember.addTarget(self, action: #selector(btnEditMembersClicked(_:)), for: .touchUpInside)
                
                if((self.ListFor == "Priority" || self.ListFor == "Tags") && taskObj.ProjectName.count > 0)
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
            
                cell.btnSelection.isHidden = (taskObj.IsTaskAssignedToMe == 1) ? false : true
                if(taskObj.ProjectTaskStatus == 3)
                {
                    cell.btnSelection.setBackgroundImage(UIImage(named: "icon_add_contact_selected"), for: .normal)
                }
                else
                {
                    cell.btnSelection.setBackgroundImage(UIImage(named: "icon_add_contact_unselected"), for: .normal)
                }
              
                cell.btnProjectIcon.isHidden = true
                cell.btnSelection.tag = indexPath.row
                cell.btnSelection.addTarget(self, action: #selector(btnMarkAsCompleteUnCompleteClicked(_:)), for: .touchUpInside)
            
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
//
                return cell
        }
        else
        {
                let cell = tableView.dequeueReusableCell(withIdentifier: "TasksPageProjectsListTblCell", for: indexPath) as! TasksPageProjectsListTblCell
                cell.selectionStyle = .none
            
                if((self.ListFor == "Inbox" || self.ListFor == "Projects") && !self.isInSearchMode)
                {
                    if(taskObj.ProjectTaskLevel == self.level + 1)
                    {
                        cell.cns_Select_icon_left.constant = 10
                    }
                    else
                    {
                        let diff = (taskObj.ProjectTaskLevel - (self.level + 1))
                        cell.cns_Select_icon_left.constant = CGFloat((25 * diff)) + 10
                    }
                
                    if(taskObj.ChildProjects.count > 0)
                    {
                        if(taskObj.ExpandedStatus == 0)
                        {
                            cell.btnRightArrow.isHidden = false
                            cell.btnDownArrow.isHidden = true
                        }
                        else
                        {
                            cell.btnRightArrow.isHidden = true
                            cell.btnDownArrow.isHidden = false
                        }
                    }
                    else
                    {
                        cell.btnRightArrow.isHidden = true
                        cell.btnDownArrow.isHidden = true
                    }
                
                    cell.btnDownArrow.tag = indexPath.row
                    cell.btnRightArrow.tag = indexPath.row
                    cell.btnRightArrow.addTarget(self, action: #selector(ExpandTaskProject), for: .touchUpInside)
                    cell.btnDownArrow.addTarget(self, action: #selector(CollapseTaskProject), for: .touchUpInside)
                }
            
                if((self.ListFor == "Priority" || self.ListFor == "Tags") && taskObj.ProjectName.count > 0)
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
        return (tableView == self.tblFlags || tableView == self.tblMembers) ? false : true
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
    
//    @available(iOS 11.0, *)
//    func tableView(_ tableView: UITableView,
//                    leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration?
//    {
//        if ((tableView == self.tblFlags || tableView == self.tblMembers))
//        {
//            return nil
//        }
//
//        let closeAction = UIContextualAction(style: .normal, title:  "Edit", handler: { (ac:UIContextualAction, view:UIView, success:(Bool) -> Void) in
//            print("OK, marked as Closed")
//            success(true)
//        })
//        //closeAction.image = UIImage(named: "tick")
//        closeAction.backgroundColor = .purple
//
//        return UISwipeActionsConfiguration(actions: [closeAction])
//    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(tableView == self.tblFlags)
        {
            self.SelectedFlag = indexPath.row + 1
            self.tblFlags.reloadData()
            return
        }
        else if(tableView == self.tblMembers) { return }
        
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
        
        if(taskObj.ProjectTaskType == "task")
        {
            if(taskObj.IsProjectTaskCreator == 1)
            {
                if(taskObj.ProjectTaskStatus == 3)
                {
                    self.showMessageAlert(message: "Can not edit completed task.")
                }
                else
                {
                    let isEditExpanded = taskObj.isEditExpanded

                    if(self.isInSearchMode)
                    {
                        self.SearchedTasks.forEach({ $0.isEditExpanded = 0 })
                    }
                    else
                    {
                        self.arTasks.forEach({ $0.isEditExpanded = 0 })
                    }

                    taskObj.isEditExpanded = (isEditExpanded == 1) ? 0 : 1
                    self.TaskIndexForOperations = indexPath.row
                    tableView.reloadData()
                    //Rows(at: [indexPath], with: .none)
                }
            }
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
    
    @objc func ExpandTaskProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)//, (self.tblData[1].2 == 1)
        {
            if(self.arTasks[indexPath.row].ChildProjects.count > 0)
            {
                self.arTasks[indexPath.row].ExpandedStatus = 1
                let index = indexPath.row + 1
                self.arTasks.insert(contentsOf:self.arTasks[indexPath.row].ChildProjects, at: index)
                var PIds = ""
                if(self.arTasks[indexPath.row].AllParentIds.count == 0)
                {
                    PIds = "\(self.arTasks[indexPath.row].ProjectTaskId!)"
                }
                else
                {
                    PIds = "\(self.arTasks[indexPath.row].AllParentIds),\( self.arTasks[indexPath.row].ProjectTaskId!)"
                }
                for k in self.arTasks[indexPath.row].ChildProjects
                {
                    k.AllParentIds = PIds
                }
                let indexPaths = (index..<index + self.arTasks[indexPath.row].ChildProjects.count).map({IndexPath(row: $0, section: 0)})
                self.tblTasks.insertRows(at: indexPaths, with: .none)
                self.tblTasks.reloadRows(at: [IndexPath(row: indexPath.row, section: 0)], with: .none)
               // self.tblTasks.reloadData()
            }
        }
        
    }
    
    @objc func CollapseTaskProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)//, (self.tblData[1].2 == 1)
        {
            let totalCount = self.arTasks.count
            self.removeChild(forTaskProject: self.arTasks[indexPath.row])
            let diff = totalCount - self.arTasks.count + 1
            let indexPaths = ((indexPath.row + 1)..<(indexPath.row + diff)).map({IndexPath(row: $0, section: 0)})
            self.tblTasks.deleteRows(at: indexPaths, with: .none)
            self.arTasks[indexPath.row].ExpandedStatus = 0
            self.tblTasks.reloadRows(at: [IndexPath(row: indexPath.row, section: 0)], with: .none)
           // self.tblTasks.reloadData()
        }
    }
    
    func removeChild(forTaskProject prj: clsTasks_SubProjectsList)
    {
        var ids = [Int]()
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty && (subprj.ExpandedStatus == 1) {
                removeChild(forTaskProject: subprj)
            }
            ids.append(subprj.ProjectTaskId)
            subprj.ExpandedStatus = 0
            subprj.AllParentIds = ""
        }
        self.arTasks = self.arTasks.filter({ !ids.contains($0.ProjectTaskId) })
    }
    
    func CallDeleteTaskService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        var taskObj : clsTasks_SubProjectsList?
        if(!self.isCurrentProjectDeletion)
        {
            taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.SelectedIndex] : self.arTasks[self.SelectedIndex]
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_task_api, parameters: [DeleteTaskKey.keyTaskId : (self.isCurrentProjectDeletion) ? self.PrjId : taskObj!.ProjectTaskId! ]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    
                    if(self.isCurrentProjectDeletion)
                    {
                        var dict : [AnyHashable : Any] = [:]
                        dict[PushNotificationKeysConstant.keyId] = self.PrjId
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: dict)
                        self.navigationController?.popToRootViewController(animated: false)
                        AppDelegate.sharedDelegate().window?.makeToast("Project Deleted Successfully.")
                    }
                    else
                    {

                        if(taskObj!.ProjectTaskType == "task")
                        {

                        }
                        else
                        {
                            var dict : [AnyHashable : Any] = [:]
                            dict[PushNotificationKeysConstant.keyId] = taskObj!.ProjectTaskId
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil, userInfo: dict)
                        }
                        
                        AppDelegate.sharedDelegate().window?.makeToast("\(taskObj!.ProjectTaskType == "task" ? "Task" : "Project" ) Deleted Successfully.")
                    }
                }
            }
        }
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
//        if(self.isFromSearch)
//        {
//            self.navigationController?.popToRootViewController(animated: false)
//        }
//        else
//        {
            self.navigationController?.popViewController(animated: false)
//        }
    }
    
    @IBAction func btnMore_Clicked(_ sender: Any)
    {
        if(self.ListFor == "Projects")
        {
                if(self.tblTasks.isEditing == true)
                {
                     self.tblTasks.isEditing = false
                     self.tblTasks.reloadData()
                     if self.isCreator == 1, #available(iOS 11.0, *), self.tblTasks.dragDelegate == nil
                     {
                        self.tblTasks.dragInteractionEnabled = true
                        self.tblTasks.dragDelegate = self
                        self.tblTasks.dropDelegate = self
                     }
                     return
                }
               let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            
                alert.addAction(UIAlertAction(title: "Add Task", style: .default, handler:{ [self] (UIAlertAction)in
                    self.child.OpenAddTaskView()
               }))
            
               alert.addAction(UIAlertAction(title: "Project Comments", style: .default, handler:{ (UIAlertAction)in

                    if(self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to view comments.")
                    }
                    else if(self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyViewComment]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to view comments.")
                    }
                    else
                    {
                          let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "CommentListVC") as! CommentListVC
                          vc.ProjectTaskId = self.PrjId
                          vc.PrjName = self.PrjName
                          vc.MemberNames = self.lblMembersName.text!
                          vc.type = "project"
                          vc.level = self.level
                          vc.isCreator = self.isCreator
                          vc.isAssignedToMe = 0
                          self.navigationController?.pushViewController(vc, animated: false)
                    }
               }))
            
               alert.addAction(UIAlertAction(title: "Project Documents", style: .default, handler:{ (UIAlertAction)in
                
                    if(self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to view attachments.")
                    }
                    else if(self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyViewDocument]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to view attachments.")
                    }
                    else
                    {
                        let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "DocumentsListVC") as! DocumentsListVC
                        vc.ProjectTaskId = self.PrjId
                        vc.PrjName = self.PrjName
                        vc.MemberNames = self.lblMembersName.text!
                        vc.type = "project"
                        vc.level = self.level
                        vc.isCreator = self.isCreator
                        vc.isAssignedToMe = 0
                        self.navigationController?.pushViewController(vc, animated: false)
                    }
               }))
            
               alert.addAction(UIAlertAction(title: "Edit Project", style: .default, handler:{ (UIAlertAction)in
                    
                    if(self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to edit project.")
                    }
                    else if(self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyEdit]!.stringValue == PermissionTo.keyCreator)
                    {
                        self.showMessageAlert(message: "You are not allowed to edit project.")
                    }
                    else
                    {
                         //self.showMessageAlert(message: "Work is in progress for edit.")
                         let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "EditProjectVC") as! EditProjectVC
                         vc.ProjectTaskId = self.PrjId
                         vc.level = self.level
                         vc.isCreator = self.isCreator
                         self.navigationController?.pushViewController(vc, animated: false)
                    }
               }))
            
               alert.addAction(UIAlertAction(title: "Delete Project", style: .default, handler: DeleteConfirm))
            
               if(self.status != 3 && self.status != 4)
               {
                   var textToShow = (self.currentStatus == "All") ? "Hide Completed Tasks" : "Show Completed Tasks"
                   alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                            self.CallListTasksAndSubProjectService(PassPara : true, KeepCurrent : false, changedFor: "task")
                   }))
                
                   textToShow = (self.currentProjectStatus == "All") ? "Hide Completed Projects" : "Show Completed Projects"
                   alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                            self.CallListTasksAndSubProjectService(PassPara : true, KeepCurrent : false, changedFor: "project")
                   }))
                
                   if(self.isCreator == 1)
                   {
                        textToShow = (self.currentReviewStatus == "Show") ? "Hide Review Projects" : "Show Review Projects"
                        alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                                 self.CallListTasksAndSubProjectService(PassPara : true, KeepCurrent : false, changedFor: "review")
                        }))
                   }
                
//                   alert.addAction(UIAlertAction(title: "Reordering", style: .default, handler:{ (UIAlertAction)in
//
//                    self.tblTasks.isEditing = true
//                    self.tblTasks.reloadData()
//                    if #available(iOS 11.0, *)
//                    {
//                        self.tblTasks.dragInteractionEnabled = false
//                        self.tblTasks.dragDelegate = nil
//                        self.tblTasks.dropDelegate = nil
//                    }
//                }))
                
//                   alert.addAction(UIAlertAction(title: "Send Project For Review", style: .default, handler:{ (UIAlertAction)in
//                        self.CallSendToReviewService()
//                   }))
               }
            
               if(self.status == 4 && self.isCreator == 1)
               {
                    alert.addAction(UIAlertAction(title: "Mark Project As Complete", style: .default, handler:{ (UIAlertAction)in
                                          self.CallMarkProjectAsCompleteService()
                    }))
               }
            
               if(self.status != 3 && self.status != 4 && self.isCreator == 1)
               {
                    alert.addAction(UIAlertAction(title: "Add Subproject", style: .default, handler:{ (UIAlertAction)in
                          let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddProjectVC") as! AddProjectVC
                        vc.isAddSubProject = true
                        vc.ProjectIdForAddSubProject = self.PrjId
                        vc.ProjectNameForAddSubProject = self.PrjName
                        self.navigationController?.pushViewController(vc, animated: false)
                    }))
               }
            
               alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
                    print("cancel")
               }))
               
               DispatchQueue.main.async
               {
                   if ( UIDevice.current.model.range(of: "iPad") != nil)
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
        else
        {
               var textToShow = (self.currentStatus == "All") ? "Hide Completed Tasks" : "Show Completed Tasks"
            
               let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            
               if(self.ListFor == "Inbox")
               {
                    alert.addAction(UIAlertAction(title: "Add Task", style: .default, handler:{ [self] (UIAlertAction)in
                        self.child.OpenAddTaskView()
                    }))
               }
            
               alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                
                (self.ListFor == "Priority") ? self.CallPriorityWiseListService(KeepCurrent: false, changedFor: "task") : ((self.ListFor == "Tags") ? self.CallByTagsListService(KeepCurrent: false, changedFor: "task") : self.CallInboxListService(PassPara : true, KeepCurrent: false))
               }))
            
               if(self.ListFor == "Priority")
               {
                        textToShow = (self.currentProjectStatus == "All") ? "Hide Completed Projects" : "Show Completed Projects"
                        alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                            
                            self.CallPriorityWiseListService(KeepCurrent: false, changedFor: "project")
                        }))
                
                        textToShow = (self.currentReviewStatus == "Show") ? "Hide Review Projects" : "Show Review Projects"
                        alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                                 self.CallPriorityWiseListService(KeepCurrent : false, changedFor: "review")
                        }))
               }
            
               if(self.ListFor == "Tags")
               {
                         textToShow = (self.currentProjectStatus == "All") ? "Hide Completed Projects" : "Show Completed Projects"
                         alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                             
                             self.CallByTagsListService(KeepCurrent: false, changedFor: "project")
                         }))
                 
                         textToShow = (self.currentReviewStatus == "Show") ? "Hide Review Projects" : "Show Review Projects"
                         alert.addAction(UIAlertAction(title: textToShow, style: .default, handler:{ (UIAlertAction)in
                                  self.CallByTagsListService(KeepCurrent : false, changedFor: "review")
                         }))
               }
            
               alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
                       print("cancel")
               }))
                  
                  DispatchQueue.main.async
                  {
                      if ( UIDevice.current.model.range(of: "iPad") != nil)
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
    
    @IBAction func btnFlagClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
             let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            if(taskObj.ProjectTaskType == "task" && taskObj.ProjectTaskStatus == 3)
            {
               self.showMessageAlert(message: "Can not edit flag for completed task.")
            }
//            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskStatus == 3)
//            {
//               self.showMessageAlert(message: "Can not edit flag for completed project.")
//            }
//            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskStatus == 4)
//            {
//               self.showMessageAlert(message: "Can not edit flag for under review project.")
//            }
            else
            {
                let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj, CheckFor : "flag")
                if(AllowedToView == true)
                {
                    self.SelectedIndexForFlag = indexPath.row
                    self.AddSchOptionsView(viewTobeAdded: self.vw_FlagContainer)
                    self.SelectedFlag = taskObj.ProjectTaskFlag
                    self.tblFlags.reloadData()
                    //self.tblFlags.selectRow(at: IndexPath(row: self.SelectedFlag - 1, section: 0), animated: false, scrollPosition: .middle)
                }
            }
        }
    }
    
    @IBAction func btnCancelFlagClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_Title.isUserInteractionEnabled = true
        self.vw_FlagContainer.removeFromSuperview()
    }
    
    @IBAction func btnAddFlagClicked(_ sender: Any)
    {
        self.CallUpdatePriorityService()
        //self.CallUpdateReminderService(reminder: self.arReminderOptions[self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)])
    }
    
    @IBAction func btnCancelMemberClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
        self.vw_Title.isUserInteractionEnabled = true
        self.vw_MembersContainer.removeFromSuperview()
    }
    
    @IBAction func btnMarkAsCompleteUnCompleteClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
               // use indexPath to get needed data
               let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
               if(taskObj.ProjectTaskStatus == 3)
               {
                   if(self.ListFor == "Inbox" || (self.ListFor == "Projects" && self.status != 3 && self.status != 4) || ((self.ListFor == "Priority" || self.ListFor == "Tags") && taskObj.ProjectStatus != 3 && taskObj.ProjectStatus != 4))
                   {
                        self.CallMarkAsCompleteUnCompleteService(taskObj: taskObj, idx : indexPath.row)
                   }
                   else
                   {
                        self.showMessageAlert(message: "Please change the project status to active to allow incompletion of task.")
                   }
               }
               else
               {
                    self.CallMarkAsCompleteUnCompleteService(taskObj: taskObj, idx : indexPath.row)
               }
        }
    }
    
    func CallMarkAsCompleteUnCompleteService(taskObj : clsTasks_SubProjectsList, idx : Int)
    {
        self.view.isUserInteractionEnabled = false
        self.view.bringSubviewToFront(self.act_indicator)
        self.act_indicator.startAnimating()
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.complete_uncomplete_task_api, parameters: [CompleteUncompleteTaskParam.keyTaskId: taskObj.ProjectTaskId! , CompleteUncompleteTaskParam.keyStatus : (taskObj.ProjectTaskStatus == 1) ? CompleteUncompleteTaskParam.keyStatusCompleted : CompleteUncompleteTaskParam.keyStatusUnCompleted]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
                  
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    var isTaskRepeating = false
                    if(taskObj.ProjectTaskStatus == 1)
                    {
                        if(response.result[MainResponseCodeConstant.keyRepeatedTask].exists())
                        {
                            isTaskRepeating = true
                            if(self.isInSearchMode)
                            {
                                self.SearchedTasks[idx] = clsTasks_SubProjectsList(fromJson: response.result[MainResponseCodeConstant.keyRepeatedTask])
                                if(self.arTasks.map({ $0.ProjectTaskId }).contains(taskObj.ProjectTaskId!))
                                {
                                    let OrgIdx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: taskObj.ProjectTaskId!)
                                    self.arTasks[OrgIdx!] = clsTasks_SubProjectsList(fromJson: response.result[MainResponseCodeConstant.keyRepeatedTask])
                                }
                            }
                            else
                            {
                                self.arTasks[idx] = clsTasks_SubProjectsList(fromJson: response.result[MainResponseCodeConstant.keyRepeatedTask])
                            }
                            self.tblTasks.reloadRows(at: [IndexPath(row: idx, section: 0)], with: .none)
                        }
                        else
                        {
                            //self.ReloadListOnCompleteUncomplete()
                            if(response.result[MainResponseCodeConstant.keyParentProjectStatus].intValue == 4)
                            {
                                   var dict2 : [AnyHashable : Any] = [:]
                                   dict2[PushNotificationKeysConstant.keyId] = taskObj.PrarentProjectId
                                   dict2[PushNotificationKeysConstant.keyStatus] = 4
                                   if(self.isCreator == 1)
                                   {
                                        dict2["RefreshDashBoard"] = 1
                                   }
                                   dict2[PushNotificationKeysConstant.keyAllParentIds] = self.AllParentProjectIds
                                   NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict2)
                            }
                            else
                            {
                                ////////////// If commited last when subtask changes - drag and drop
                                if(self.currentStatus == "All")
                                {
                                    self.ReloadListOnCompleteUncomplete()
                                }
                                  ///////// For Notification Change
//                                else
//                                {
//                                    if(self.isInSearchMode)
//                                    {
//                                        if(idx < self.SearchedTasks.count)
//                                        {
//                                            self.SearchedTasks.remove(at: idx)
//                                            if(self.arTasks.map({ $0.ProjectTaskId }).contains(taskObj.ProjectTaskId!))
//                                            {
//                                                let newidx = self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: taskObj.ProjectTaskId!)!
//                                                if(newidx < self.arTasks.count)
//                                                {
//                                                    self.arTasks.remove(at: newidx)
//                                                }
//                                            }
//
//                                            self.tblTasks.beginUpdates()
//                                            self.tblTasks.deleteRows(at: [IndexPath(row: idx, section: 0)] , with: .none)
//                                            self.tblTasks.endUpdates()
//                                        }
//                                    }
//                                    else
//                                    {
//                                        if(idx < self.arTasks.count)
//                                        {
//                                            self.arTasks.remove(at: idx)
//
//                                            self.tblTasks.beginUpdates()
//                                            self.tblTasks.deleteRows(at: [IndexPath(row: idx, section: 0)] , with: .none)
//                                            self.tblTasks.endUpdates()
//                                        }
//                                    }
//
//                                }
                                  ///////// End For Notification Change
                            }
                        }
                          ///////// For Notification Change
//                        if((self.ListFor == "Projects" || self.ListFor == "Priority" || self.ListFor == "Tags") && isTaskRepeating == false)
//                        {
//                               var dict : [AnyHashable : Any] = [:]
//                               dict["Decrement"] = 1
//                               dict[PushNotificationKeysConstant.keyParentId] =  (self.ListFor == "Projects") ? self.PrjId : taskObj.PrarentProjectId
//                               NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
//                        }
                          ///////// End For Notification Change
                        self.view.makeToast("Task Completed Successfully.")
                    }
                    else if(taskObj.ProjectTaskStatus == 3)
                    {
                         self.ReloadListOnCompleteUncomplete()
//                       if(self.isInSearchMode)
//                       {
//                           self.SearchedTasks[idx].ProjectTaskStatus = 1
//                           if(self.arTasks.map({ $0.ProjectTaskId }).contains(taskObj.ProjectTaskId!))
//                           {
//                               self.arTasks[self.arTasks.map({ $0.ProjectTaskId }).firstIndex(of: taskObj.ProjectTaskId!)!].ProjectTaskStatus = 1
//                           }
//                       }
//                       else
//                       {
//                           self.arTasks[idx].ProjectTaskStatus = 1
//                       }
//                       self.tblTasks.reloadRows(at: [IndexPath(row: idx, section: 0)] , with: .none)

                        ///////// For Notification Change
//                       if(self.ListFor == "Projects" || self.ListFor == "Priority" || self.ListFor == "Tags")
//                       {
//                              var dict : [AnyHashable : Any] = [:]
//                              dict["Increment"] = 1
//                              dict[PushNotificationKeysConstant.keyId] =  (self.ListFor == "Projects") ? self.PrjId : taskObj.PrarentProjectId
//                              NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil, userInfo: dict)
//                       }
                        ///////// End For Notification Change
                       self.view.makeToast("Task Incompleted Successfully.")
                    }
                 }
                 else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                 {
                       self.showMessageAlert(message: "Please Complete all subtasks first to complete this task.")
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
    
    func checkEditMemberPermission(taskObj : clsTasks_SubProjectsList) -> Bool
    {
        var AllowedToView = false
        if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel == 1 &&  taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
        {
            //self.showMessageAlert(message: "You are not allowed to edit members.")
        }
        else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskLevel > 1 && taskObj.IsProjectTaskCreator == 0 &&  AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
        {
            //self.showMessageAlert(message: "You are not allowed to edit members.")
        }
        else if(taskObj.ProjectTaskType == "task" &&  taskObj.IsProjectTaskCreator == 0)
        {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
            {
                //self.showMessageAlert(message: "You are not allowed to edit members.")
            }
            else if(taskObj.IsTaskAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyTaskMembers)
            {
                //self.showMessageAlert(message: "You are not allowed to edit members.")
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
        
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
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
        
    @IBAction func btnEditMembersClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            if(taskObj.ProjectTaskStatus == 3)
            {
                self.showMessageAlert(message: "Can not edit member for completed task.")
            }
            else if(taskObj.BaseParentId == 0)
            {
                self.showMessageAlert(message: "Can not edit member for inbox task.")
            }
            else
            //if(taskObj.MemberNames.count > 0)
            {
                let AllowedToView = self.checkEditMemberPermission(taskObj: taskObj)
                if(AllowedToView == true)
                {
                    let memberListVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "MembersForEditTaskVC") as! MembersForEditTaskVC
                    memberListVC.arOnlyEmailIds = taskObj.MemberEmails.split(separator: ",").map(String.init)
                    //if(self.lblContactNames.title(for: .normal) != "No Member")
                    memberListVC.arCurrentTags = taskObj.MemberNames!.split(separator: ",").map(String.init)
                    memberListVC.calledFrom = "TasksList"
                    memberListVC.PrjId = taskObj.PrarentProjectId
                    memberListVC.TaskId = taskObj.ProjectTaskId
                    self.navigationController?.pushViewController(memberListVC, animated: false)
                }
                else
                {
                    self.SelectedIndexForMembers = indexPath.row
                    let memberCnt = taskObj.MemberNames!.split(separator: ",").map(String.init).count
                    if(memberCnt == 0)
                    {
                        self.showMessageAlert(message: "No other member found.")
                    }
                    if(44.0 * CGFloat(memberCnt) > 264)
                    {
                        self.cns_MemberList_height.constant = 264
                        self.tblMembers.isScrollEnabled = true
                    }
                    else
                    {
                        self.cns_MemberList_height.constant = (44.0 * CGFloat(memberCnt))
                        self.tblMembers.isScrollEnabled = false
                    }
                    //self.AddSchOptionsView(viewTobeAdded: self.vw_MembersContainer)
                    
                    self.view.endEditing(true)
                    self.vw_clearBG.isHidden = false
                    self.vw_header.isUserInteractionEnabled = false
                    self.vw_Title.isUserInteractionEnabled = false
                          let wd = UIScreen.main.bounds.size.width
                    self.vw_MembersContainer.frame = CGRect(x: (wd - pickerWidth)/2, y: ((UIScreen.main.bounds.size.height - self.cns_MemberList_height.constant + 31)/2), width: pickerWidth, height: self.cns_MemberList_height.constant + 31)
                    self.tblMembers.reloadData()
                    self.view.addSubview(self.vw_MembersContainer)
                }
            }
        }
    }
    
    @IBAction func btnScheduleDateClicked(_ sender: Any)
    {
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
        let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj)
        if(AllowedToView == true)
        {
           self.AddSchOptionsView(viewTobeAdded: self.vw_DatePickerContainer)
           let dateFormatter = DateFormatter()
           let objTask = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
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
        let taskObj = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
        let AllowedToView = self.checkEditTaskPermission(taskObj: taskObj)
        if(AllowedToView == true)
        {
           let objTask = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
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
    
    @IBAction func btnEditTagsClicked(_ sender: Any)
    {
        let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblTasks)
        if let indexPath = self.tblTasks.indexPathForRow(at: hitPoint)
        {
        
            let taskObj = (self.isInSearchMode) ? self.SearchedTasks[indexPath.row] : self.arTasks[indexPath.row]
            if(taskObj.ProjectTaskType == "task" && taskObj.ProjectTaskStatus == 3)
            {
               self.showMessageAlert(message: "Can not edit tags for completed task.")
            }
//            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskStatus == 3)
//            {
//               self.showMessageAlert(message: "Can not edit tags for completed project.")
//            }
//            else if(taskObj.ProjectTaskType == "project" && taskObj.ProjectTaskStatus == 4)
//            {
//               self.showMessageAlert(message: "Can not edit tags for under review project.")
//            }
            else
            {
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
                   vc.MemberNames = self.lblMembersName.text!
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
                vc.MemberNames = self.lblMembersName.text!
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
        self.vw_header.isUserInteractionEnabled = false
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
    
    @IBAction func btnCancelSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearBG.isHidden = true
        self.vw_header.isUserInteractionEnabled = true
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
        self.vw_header.isUserInteractionEnabled = true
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
    
    
    func CallListTasksAndSubProjectService(PassPara : Bool, KeepCurrent : Bool, changedFor : String)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        var params = [TasksListByPrjParam.keyProjectId : self.PrjId]
        
        if(PassPara == true)
        {
            if(KeepCurrent == true || changedFor == "review")
            {
                params[TasksListByPrjParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
                params[TasksListByPrjParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            }
            else if(changedFor == "task")
            {
               params[TasksListByPrjParam.keyIsCompleted] = (self.currentStatus == "All") ? 0 : 1
               params[TasksListByPrjParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            }
            else if(changedFor == "project")
            {
               params[TasksListByPrjParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
               params[TasksListByPrjParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 0 : 1
            }
            if(self.isCreator == 1)
            {
                if(changedFor == "review")
                {
                     params[TasksListByPrjParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 0 : 1
                }
                else
                {
                     params[TasksListByPrjParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
                }
            }
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.tasks_list_of_prj_api, parameters: params) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    
                    self.isInSearchMode = false
                    self.scrBar.resignFirstResponder()
                    self.scrBar.text = ""
                    
                    if(PassPara == true && KeepCurrent == false)
                    {
                        if(changedFor == "task")
                        {
                            self.currentStatus = (self.currentStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "project")
                        {
                            self.currentProjectStatus = (self.currentProjectStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "review")
                        {
                            self.currentReviewStatus = (self.currentReviewStatus == "Show") ? "Hide" : "Show"
                        }
                    }
                    print("success")
                    self.arTasks.removeAll()
                    self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyData].arrayValue.compactMap(clsTasks_SubProjectsList.init))
//                    self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                    self.lblNoDataFound.isHidden = (self.arTasks.count == 0) ? false : true
                    self.tblTasks.reloadData()
                    let arMembers : [String] = response.result[MainResponseCodeConstant.keyMembersList].arrayValue.map({ $0.stringValue })
                    self.lblMembersName.text = arMembers.joined(separator: ",")
                    self.repeatVal = response.result[MainResponseCodeConstant.keyRepeat].stringValue
                    self.level = response.result[MainResponseCodeConstant.keyProjectLevel].intValue
                    self.isCreator = response.result[MainResponseCodeConstant.keyIsCreator].intValue
                    self.status = response.result[MainResponseCodeConstant.keyProjectStatus].intValue
                    if(response.result[PushNotificationKeysConstant.keyAllParentIds].exists())
                    {
                        self.AllParentProjectIds = response.result[PushNotificationKeysConstant.keyAllParentIds].stringValue
                    }
                    if(self.status == 3 || self.status == 4 || self.status == 5)
                    {
                        if(self.status == 3 || self.status == 4)
                        {
                            self.currentStatus = "All"
                            self.currentProjectStatus = "All"
                            self.currentReviewStatus = "Show"
                        }
                        self.imgProjectStatus.image = (self.status == 3) ? UIImage(named: "icon_show_complete") : ((self.status == 4) ? UIImage(named: "icon_show_review") : UIImage(named: "icon_show_onhold"))
                        self.cns_ImgReviewHeight.constant = 18
                        self.cns_ImgReviewRight.constant = 5
                        self.cns_ImgReviewLeft.constant = 15
                    }
                    
                    if(self.repeatVal == "" || self.repeatVal == "Never")
                    {
                        self.cns_icon_repeat_right.constant = 0
                        self.cns_icon_repeat_height.constant = 0
                    }
                    else
                    {
                        self.cns_icon_repeat_right.constant = 5
                        self.cns_icon_repeat_height.constant = 15
                    }
                    
                    if((PassPara == false && self.isFromSearch == true) || (PassPara == true && self.NeedToShowCompletedTask == true && self.isFromSearch == true))
                    {
                        self.NeedToShowCompletedTask = false
                        let indxArr = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == self.SelectedIdForHighlight}).map({ $0.offset })
                        if(indxArr.count > 0)
                        {
                            self.tblTasks.scrollToRow(at: IndexPath(row: indxArr[0], section: 0), at: .middle, animated: false)
//                            let cl = self.tblTasks.cellForRow(at: IndexPath(row: indxArr[0], section: 0))
//                            cl?.contentView.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
                            //self.tblTasks.reloadRows(at: [IndexPath(row: indxArr[0], section: 0)], with: .none)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                self.SelectedIdForHighlight = 0
                                self.tblTasks.reloadRows(at: [IndexPath(row: indxArr[0], section: 0)], with: .none)
//                                let cl = self.tblTasks.cellForRow(at: IndexPath(row: indxArr[0], section: 0))
//                                cl?.contentView.backgroundColor = UIColor.clear
                            }
                        }
                    }
                    
                    if self.isCreator == 1, #available(iOS 11.0, *), self.tblTasks.dragDelegate == nil
                    {
                         self.tblTasks.dragInteractionEnabled = true
                         self.tblTasks.dragDelegate = self
                         self.tblTasks.dropDelegate = self
                    }
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeThree)
                {
                    CommonUtility.shared.showErrorAlertOnWindow(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    self.navigationController?.popToRootViewController(animated: true)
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
    
    func CallPriorityWiseListService(KeepCurrent : Bool, changedFor : String)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        var params = [TasksListByPriorityParam.keyPriority : self.PrjId]
        
        if(KeepCurrent == true)
        {
            params[TasksListByPriorityParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "task")
        {
            params[TasksListByPriorityParam.keyIsCompleted] = (self.currentStatus == "All") ? 0 : 1
            params[TasksListByPriorityParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "project")
        {
            params[TasksListByPriorityParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 0 : 1
            params[TasksListByPriorityParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "review")
        {
            params[TasksListByPriorityParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByPriorityParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 0 : 1
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.tasks_list_by_priority_api, parameters: params) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.isInSearchMode = false
                    self.scrBar.resignFirstResponder()
                    self.scrBar.text = ""
                    
                    if(KeepCurrent == false)
                    {
                        if(changedFor == "task")
                        {
                            self.currentStatus = (self.currentStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "project")
                        {
                            self.currentProjectStatus = (self.currentProjectStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "review")
                        {
                            self.currentReviewStatus = (self.currentReviewStatus == "Show") ? "Hide" : "Show"
                        }
                    }
                    
                    print("success")
                    self.arTasks.removeAll()
                    self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyTasksList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                     self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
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
    
    func CallByTagsListService(KeepCurrent : Bool, changedFor : String)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        var params = [TasksListByTagsParam.keyTagId : self.PrjId]
        
        if(KeepCurrent == true)
        {
            params[TasksListByTagsParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "task")
        {
            params[TasksListByTagsParam.keyIsCompleted] = (self.currentStatus == "All") ? 0 : 1
            params[TasksListByTagsParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "project")
        {
            params[TasksListByTagsParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 0 : 1
            params[TasksListByTagsParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 1 : 0
        }
        else if(changedFor == "review")
        {
            params[TasksListByTagsParam.keyIsCompleted] = (self.currentStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectCompleted] = (self.currentProjectStatus == "All") ? 1 : 0
            params[TasksListByTagsParam.keyIsProjectReview] = (self.currentReviewStatus == "Show") ? 0 : 1
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.tasks_list_by_tags_api, parameters: params) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    self.isInSearchMode = false
                    self.scrBar.resignFirstResponder()
                    self.scrBar.text = ""
                    
                    if(KeepCurrent == false)
                    {
                        if(changedFor == "task")
                        {
                            self.currentStatus = (self.currentStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "project")
                        {
                            self.currentProjectStatus = (self.currentProjectStatus == "All") ? "OnlyUnCompleted" : "All"
                        }
                        else if(changedFor == "review")
                        {
                            self.currentReviewStatus = (self.currentReviewStatus == "Show") ? "Hide" : "Show"
                        }
                    }
                    
                    print("success")
                    self.arTasks.removeAll()
                    self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyTasksList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                     self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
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
    
    func CallInboxListService(PassPara : Bool, KeepCurrent : Bool)
    {
         self.view.isUserInteractionEnabled = false
         self.act_indicator.startAnimating()
        
         var params = [TasksListByPrjParam.keyIsCompleted : (self.currentStatus == "All") ? 0 : 1]
        
         if(KeepCurrent == true)
         {
            params = [TasksListByPrjParam.keyIsCompleted : (self.currentStatus == "All") ? 1 : 0]
         }
        
         NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.tasks_list_of_inbox_api, parameters: params) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                     
                     if(KeepCurrent == false)
                     {
                         self.currentStatus = (self.currentStatus == "All") ? "OnlyUnCompleted" : "All"
                     }
                    
                     self.isInSearchMode = false
                     self.scrBar.resignFirstResponder()
                     self.scrBar.text = ""
                    
                     print("success")
                     self.arTasks.removeAll()
                     self.arTasks.append(contentsOf: response.result[MainResponseCodeConstant.keyTasksList].arrayValue.compactMap(clsTasks_SubProjectsList.init))
                    self.lblNoDataFound.isHidden = (self.arTasks.count == 0) ? false : true
                    self.tblTasks.reloadData()
                    
                    if((PassPara == false && self.isFromSearch == true) || (PassPara == true && self.NeedToShowCompletedTask == true && self.isFromSearch == true))
                    {
                        self.NeedToShowCompletedTask = false
                        let indxArr = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == self.SelectedIdForHighlight}).map({ $0.offset })
                        if(indxArr.count > 0)
                        {
                            self.tblTasks.scrollToRow(at: IndexPath(row: indxArr[0], section: 0), at: .middle, animated: false)

                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                self.SelectedIdForHighlight = 0
                                self.tblTasks.reloadRows(at: [IndexPath(row: indxArr[0], section: 0)], with: .none)
                            }
                        }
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
    
   func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            self.scrBar.resignFirstResponder()
    }
        
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            self.isInSearchMode = false
            self.scrBar.resignFirstResponder()
            self.scrBar.text = ""
            self.lblNoDataFound.text = self.NoDataFoundMsg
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
            self.lblNoDataFound.text = self.NoDataFoundMsg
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
    
    func CallUpdateReminderService(reminder : String)
    {
        self.view.isUserInteractionEnabled = false
        self.view.bringSubviewToFront(self.act_indicator)
        self.act_indicator.startAnimating()
        let objTask = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_reminder_api, parameters: [UpdateReminderParam.keyProjectTaskId: objTask.ProjectTaskId! , UpdateReminderParam.keyReminder : reminder]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
             self.vw_header.isUserInteractionEnabled = true
             self.vw_Title.isUserInteractionEnabled = true
             self.vw_ReptRemndContainer.removeFromSuperview()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                    
                     objTask.Reminder = reminder
                     if(self.isInSearchMode && self.arTasks.map({ $0.ProjectTaskId }).contains(objTask.ProjectTaskId!))
                     {
                        self.arTasks.filter({ $0.ProjectTaskId == objTask.ProjectTaskId! }).forEach({ $0.Reminder = reminder })
                        
                     }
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
        let objTask = (self.isInSearchMode) ? self.SearchedTasks[self.TaskIndexForOperations] : self.arTasks[self.TaskIndexForOperations]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_due_date_api, parameters: [UpdateReminderParam.keyProjectTaskId: objTask.ProjectTaskId! , UpdateDueDateParam.keyDueDate : self.OnlyDate, UpdateDueDateParam.keyDueDateTime : self.OnlyTime]) { (response) in
            
             self.view.isUserInteractionEnabled = true
             self.act_indicator.stopAnimating()
             self.vw_clearBG.isHidden = true
             self.vw_header.isUserInteractionEnabled = true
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
                    
                     if(self.isInSearchMode && self.arTasks.map({ $0.ProjectTaskId }).contains(objTask.ProjectTaskId!))
                     {
                         self.arTasks.filter({ $0.ProjectTaskId == objTask.ProjectTaskId! }).forEach({
                            $0.DueDate = response.result[TasksSubProjectsListKeys.DueDate].stringValue
                            $0.OriginalDueDate = response.result[TasksSubProjectsListKeys.OriginalDueDate].stringValue
                            $0.OriginalDueDateTime = response.result[TasksSubProjectsListKeys.OriginalDueDateTime].stringValue
                         })
                     }
                    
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
    
    func removeCurrentSelectedProject()
    {
        if(child.selectedProjectId == self.PrjId)
        {
            for tg in child.tagsView.tagViews
            {
                if(tg.image(for: .normal) == UIImage(named: "icon_projects_list_padding") || tg.image(for: .normal) == UIImage(named: "icon_assign_task_padding"))
                {
                child.tagsView.removeTagView(tg)
                //tg.setTitle(self.arProjectsWithChildren[indexPath.row].ProjectName, for: .normal)
                //break;
                }
            }
        }
    }
    
    func CallSendToReviewService()
    {
       self.view.isUserInteractionEnabled = false
       self.view.bringSubviewToFront(self.act_indicator)
       self.act_indicator.startAnimating()
              
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.send_to_review_api, parameters: [SendToReviewParam.keyProjectId: self.PrjId]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
                  
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    var dict : [AnyHashable : Any] = [:]
                    dict[PushNotificationKeysConstant.keyId] = self.PrjId
                    dict[PushNotificationKeysConstant.keyStatus] = 4
                    dict[PushNotificationKeysConstant.keyAllParentIds] = self.AllParentProjectIds
                    if(self.isCreator == 1)
                    {
                        dict["RefreshDashBoard"] = 1
                    }
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict)
                    self.view.makeToast("Project is successfully sent for review.")
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeTwo)
                {
                    self.showMessageAlert(message: "Project is already sent for Review.")
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                {
                    self.showMessageAlert(message: "Please Complete all tasks and Sub-Projects of this project first to send this project for review.")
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

    func CallMarkProjectAsCompleteService()
    {
          self.view.isUserInteractionEnabled = false
          self.view.bringSubviewToFront(self.act_indicator)
          self.act_indicator.startAnimating()
                 
           NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.mark_project_as_complete_api, parameters: [MarkProjectAsCompleteParam.keyProjectId: self.PrjId]) { (response) in
              
               self.view.isUserInteractionEnabled = true
               self.act_indicator.stopAnimating()
                     
               if (response.error == nil)
               {
                   if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                   {
                      var dict : [AnyHashable : Any] = [:]
                      dict[PushNotificationKeysConstant.keyId] = self.PrjId
                      dict[PushNotificationKeysConstant.keyAllParentIds] = self.AllParentProjectIds
                    
                      if(response.result[MainResponseCodeConstant.keyRepeatedProject].exists())
                      {
                            dict[PushNotificationKeysConstant.keyStatus] = 1
                            self.view.makeToast("Project is marked as completed successfully and new instance of the project is created as this is repeating project.")
                        
                            var dict2 : [AnyHashable : Any] = [:]
                            dict2[PushNotificationKeysConstant.keyId] = self.PrjId
                            dict2[PushNotificationKeysConstant.keyAllParentIds] = self.AllParentProjectIds
                            dict2[PushNotificationKeysConstant.keyTaskDetails] = clsTasks_SubProjectsList(fromJson: response.result[MainResponseCodeConstant.keyRepeatedProject])
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateRepeatingProjectDetails), object: nil, userInfo: dict2)
                      }
                      else
                      {
                            dict[PushNotificationKeysConstant.keyStatus] = 3
//                            if(self.level == 1)
//                            {
                                dict["RefreshDashBoard"] = 1
//                            }
                            if(self.level > 1) //else
                            {
                                if(response.result[MainResponseCodeConstant.keyParentProjectStatus].intValue == 4)
                                {
                                    var dict2 : [AnyHashable : Any] = [:]
                                    dict2[PushNotificationKeysConstant.keyId] = response.result[MainResponseCodeConstant.keyParentProjectId].intValue
                                    dict2[PushNotificationKeysConstant.keyStatus] = 4
                                    if(self.isCreator == 1)
                                    {
                                        dict2["RefreshDashBoard"] = 1
                                    }
                                    
                                    dict2[PushNotificationKeysConstant.keyAllParentIds] = self.AllParentProjectIds
                                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict2)
                                }
                            }
                        
                            self.view.makeToast("Project is marked as completed successfully.")
                      }
                                        
                       NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict)
                   }
//                   else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeTwo)
//                   {
//                       self.showMessageAlert(message: "Project is already sent for Review.")
//                   }
                   else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                   {
                       self.showMessageAlert(message: "Please Complete all tasks and Sub-Projects of this project first to mark this project as complete.")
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
             self.vw_header.isUserInteractionEnabled = true
             self.vw_Title.isUserInteractionEnabled = true
             self.vw_FlagContainer.removeFromSuperview()
        
             if (response.error == nil)
             {
                 if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                 {
                     if(self.ListFor == "Priority")
                     {
                        if(objTask.ProjectTaskFlag != self.SelectedFlag)
                        {
                            if(self.isInSearchMode)
                            {
                              self.SearchedTasks.remove(at: self.SelectedIndexForFlag)
                              
                                if(self.arTasks.map({ $0.ProjectTaskId }).contains(objTask.ProjectTaskId!))
                                {
                                    let matchedIndx = self.arTasks.enumerated().filter({ $0.element.ProjectTaskId == objTask.ProjectTaskId! }).map({ $0.offset })
                                    if(matchedIndx.count > 0)
                                    {
                                        self.arTasks.remove(at: matchedIndx[0])
                                    }
                                }
                            }
                            else
                            {
                                self.arTasks.remove(at: self.SelectedIndexForFlag)
                            }
                            
                            self.tblTasks.deleteRows(at: [IndexPath(row: self.SelectedIndexForFlag, section: 0)], with: .none)
                        }
                     }
                     else
                     {
                            objTask.ProjectTaskFlag = self.SelectedFlag
                            if(self.isInSearchMode && self.arTasks.map({ $0.ProjectTaskId }).contains(objTask.ProjectTaskId!))
                            {
                                    self.arTasks.filter({ $0.ProjectTaskId == objTask.ProjectTaskId! }).forEach({ $0.ProjectTaskFlag = self.SelectedFlag })
        
                            }
                            self.tblTasks.reloadRows(at: [IndexPath(row: self.SelectedIndexForFlag, section: 0)], with: .none)
                     }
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
    
    func CallMoveTaskService(project_task_id : Int, parent_id : Int, Option : String, Order : Int, calledFor : String)
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        var params = [MoveTaskKey.keyParentTaskId : project_task_id, MoveTaskKey.keyParentId : parent_id, MoveTaskKey.keySelectedOption : Option ] as [String : Any]
        if(Order != 0)
        {
            params[MoveTaskKey.keyOrder] = Order
        }
        print("Ordering B4 Move : \(self.arTasks.map({ $0.Order }))")
        print("parameters for move are params : \(params)")
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.move_task_api, parameters: params) { (response) in
          
              self.view.isUserInteractionEnabled = true
              self.act_indicator.stopAnimating()
            
              if (response.error == nil)
              {
                  if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                  {
//                      if(calledFor == "Move")
//                      {
//                           self.view.makeToast("Move Successfully Completed.")
//                      }
//                      else
//                      {
//                           self.view.makeToast("Order Successfully Changed.")
//                      }
//                      self.ReloadListOnCompleteUncomplete()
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
