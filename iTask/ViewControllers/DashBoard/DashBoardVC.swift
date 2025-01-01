//
//  DashBoardVC.swift
//  iTask
//
//  Created by Intelli on 2019-08-19.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import Toast_Swift

class DashBoardVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIGestureRecognizerDelegate, AddTaskVCDelegate
{

    @IBOutlet weak var tblDashBoard: UITableView!
    @IBOutlet var vw_HeaderDashboard: UIView!
    @IBOutlet var vw_clearBG: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet var vw_AddTagContainer: UIView!
    @IBOutlet var txtTagName: UITextField!
    @IBOutlet var lblTagPopUpTitle: UILabel!
    @IBOutlet var cns_txtTagName_height: NSLayoutConstraint!
    @IBOutlet var btnNotificationCount: UIButton!
    
    //[(Int , String, Int, [(Int , String, Int, Int)], Int)]
    var tblData : [(String , String, Int)] = []
    var arProjects : [clsProject] = []
    var arProjectsWithChildren : [clsProject] = []
    var arCompletedProjects : [clsProject] = []
    var arCompletedProjectsWithChildren : [clsProject] = []
    var arFlagged : [String] = []
    var keyboardHeight: CGFloat = 256.0
    var EditDeleteTagSelectedIndex = 0
    var topPadding : CGFloat? = 0
    let child =  StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddTaskVC") as! AddTaskVC
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if #available(iOS 11.0, *)
        {
            let window = UIApplication.shared.keyWindow
            self.topPadding = window?.safeAreaInsets.top
        }

        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_txtTagName_height.constant = 45
        }
        
        self.addAddTaskButton()
        
        NotificationCenter.default.addObserver(self, selector: #selector(AddTaskDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddTaskDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(AddProjectDone), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(TaskCountUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyTaskCountUpdated), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDeleted), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectNameEdited), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectNameEdited), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectStatusChanged), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectParentEdited), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(RefreshNotificationCount), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRefreshNotificationCount), object: nil)
        
        self.CallDashboardListService()
        //self.CallListProjectsService()
        
        let pan = UIPanGestureRecognizer.init(target: self, action: #selector(handlePan(recognizer:)))
        pan.delegate = self
        //self.btnAddTask.addGestureRecognizer(pan)
        
        self.vw_HeaderDashboard.isUserInteractionEnabled = true
        self.vw_clearBG.isHidden = true
        
        self.tblData.append(("Inbox","icon_dashboard_inbox",0))
        self.tblData.append(("Projects","",0))
        self.tblData.append(("Flagged","icon_dashboard_flag",0))
        self.tblData.append(("Review","icon_dashboard_review",0))
        self.tblData.append(("Tags","icon_dashboard_tag",0))
        self.tblData.append(("Completed Projects","",0))
           
        self.txtTagName.attributedPlaceholder = NSAttributedString(string: "Type tag name",
                                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.txtaddTaskColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)])
        
        self.tblDashBoard.register(UINib(nibName: "DashBoardTblCell", bundle: nil), forCellReuseIdentifier: "DashBoardTblCell")
        self.tblDashBoard.register(UINib(nibName: "ProjectsListTblCell", bundle: nil), forCellReuseIdentifier: "ProjectsListTblCell")
        self.tblDashBoard.register(UINib(nibName: "TagsListTblCell", bundle: nil), forCellReuseIdentifier: "TagsListTblCell")
        self.tblDashBoard.register(UINib(nibName: "FlaggedListTblCell", bundle: nil), forCellReuseIdentifier: "FlaggedListTblCell")
     
        self.arFlagged.append("Priority 1")
        self.arFlagged.append("Priority 2")
        self.arFlagged.append("Priority 3")
        self.arFlagged.append("Priority 4")
        
        // Do any additional setup after loading the view.
    }
    
    @objc func handlePan(recognizer: UIPanGestureRecognizer) {
        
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
    
    func setInteractionAndBg(val : Bool, ApplyOnBaseView : Bool)
    {
        self.vw_HeaderDashboard.isUserInteractionEnabled = val
        //self.vw_Title.isUserInteractionEnabled = val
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
//        if(self.PrjId == PrjId)
//        {
//            self.ReloadListOnCompleteUncomplete()
//        }
//
//        if(self.ListFor == "Projects" && self.status != 3 && self.status != 4)
//        {
//           child.selectProjectByDefault(ProjectName: self.PrjName, ProjectId: self.PrjId)
//        }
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
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // CommonUtility.shared.setStatusBarAppearance()
        
        IQKeyboardManager.shared.enable = false
        IQKeyboardManager.shared.enableAutoToolbar = false
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillAppear(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillDisappear(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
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
    
    func AddChildrenToCompleted(forProject prj: clsProject) {
        self.arCompletedProjectsWithChildren.append(prj)
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty  {
                AddChildrenToCompleted(forProject: subprj)
            }
            else
            {
                self.arCompletedProjectsWithChildren.append(subprj)
            }
        }
    }
    
    func AddChildrenForAddTaskPrjList(forProject prj: clsProject) {
        AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.append(prj)
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty  {
                AddChildrenForAddTaskPrjList(forProject: subprj)
            }
            else
            {
                AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.append(subprj)
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        NotificationCenter.default.removeObserver(self, name:  UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification , object: nil)
    }
    
    @IBAction func btnNotificationClicked(_ sender: Any)
    {
        let notiVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "NotificationListVC")
        self.navigationController?.pushViewController(notiVC, animated: false)
    }
    
    @IBAction func btnSearchClicked(_ sender: Any)
    {
        let srcVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "SearchVC")
        self.navigationController?.pushViewController(srcVC, animated: false)
    }
    
    @IBAction func btnSettingsClicked(_ sender: Any)
    {
        let settingVC = StoryBoardConstant.SETTINGS_STORYBOARD.instantiateViewController(withIdentifier: "SettingsVC")
        self.navigationController?.pushViewController(settingVC, animated: false)
    }
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return self.tblData.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        if(self.tblData[section].2 == 0)
        {
            return 1
        }
        else
        {
            if(section == 1)
            {
                return self.arProjects.count + 1
            }
            else if(section == 2)
            {
                return self.arFlagged.count + 1
            }
            else if(section == 4)
            {
                return AppDelegate.sharedDelegate().arDashboardTags.count + 1
            }
            else if(section == 5)
            {
                return self.arCompletedProjects.count + 1
            }
            else
            {
                return 1
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return 54.0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if(indexPath.row == 0)
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "DashBoardTblCell", for: indexPath) as! DashBoardTblCell
            cell.selectionStyle = .none
            
            if(indexPath.section == 1 || indexPath.section == 5)
            {
                cell.lblCount.isHidden = false
                cell.imgIcon.isHidden = true
                cell.lblCount.text = (indexPath.section == 1) ? "\(self.arProjectsWithChildren.count)" : "\(self.arCompletedProjectsWithChildren.count)"
            }
            else
            {
                cell.lblCount.isHidden = true
                cell.imgIcon.isHidden = false
                cell.imgIcon.image = UIImage(named: self.tblData[indexPath.section].1)
            }
            
            cell.lblTitle.text = self.tblData[indexPath.section].0
            
            if(self.tblData[indexPath.section].2 == 0)
            {
                cell.btnDownArrow.isHidden = true
                cell.btnRightArrow.isHidden = false
                cell.contentView.backgroundColor = UIColor.clear
                //setBackgroundImage(UIImage(named: "icon_right_arrow"), for: .normal)
            }
            else
            {
                cell.btnDownArrow.isHidden = false
                cell.btnRightArrow.isHidden = true
                cell.contentView.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
            }
            
            if(indexPath.section == 0 || indexPath.section == 3)
            {
                cell.btnRightArrow.isHidden = true
                cell.btnDownArrow.isHidden = true
                cell.btnPlus.isHidden = true
            }
            else if(indexPath.section == 2 || indexPath.section == 5)
            {
                cell.btnPlus.isHidden = true
            }
            else
            {
                cell.btnPlus.isHidden = false
            }
            
            cell.btnDownArrow.tag = indexPath.section
            cell.btnRightArrow.tag = indexPath.section
            cell.btnPlus.tag = indexPath.section
            cell.btnDownArrow.addTarget(self, action: #selector(CollapseRow), for: .touchUpInside)
            cell.btnRightArrow.addTarget(self, action: #selector(ExpandRow), for: .touchUpInside)
            cell.btnPlus.addTarget(self, action: #selector(AddClicked), for: .touchUpInside)
            
            return cell
        }
        else
        {
            if(indexPath.section == 1)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ProjectsListTblCell", for: indexPath) as! ProjectsListTblCell
                cell.selectionStyle = .none
                
                cell.cns_TaskCount_right.constant = 60
                cell.lblTitle.text = self.arProjects[indexPath.row - 1].ProjectName
                cell.lblTaskCount.text = String(self.arProjects[indexPath.row - 1].NoOfTasks)
                if(self.arProjects[indexPath.row - 1].ChildProjects.count == 0)
                {
                    cell.btnRightArrow.isHidden = true
                    cell.btnDownArrow.isHidden = true
                }
                else
                {
                    if(self.arProjects[indexPath.row - 1].ExpandedStatus == 0)
                    {
                        cell.btnDownArrow.isHidden = true
                        cell.btnRightArrow.isHidden = false
                        //setBackgroundImage(UIImage(named: "icon_right_arrow"), for: .normal)
                    }
                    else
                    {
                        cell.btnDownArrow.isHidden = false
                        cell.btnRightArrow.isHidden = true
                    }
                }
                
                cell.vwProjectIcon.backgroundColor = UIColor(hex: self.arProjects[indexPath.row - 1].ProjectColor)
               
                if(self.arProjects[indexPath.row - 1].ProjectLevel == 1)
                {
                   cell.cns_prjIcon_left.constant = 27
                   cell.cns_prjTitle_left.constant = 27
                }
                else
                {
                    if(self.arProjects[indexPath.row - 1].ProjectLevel == 2)
                    {
                        cell.cns_prjIcon_left.constant = 64
                    }
                    else
                    {
                        cell.cns_prjIcon_left.constant = CGFloat(64 + (10 * (self.arProjects[indexPath.row - 1].ProjectLevel - 2)) + (15 * (self.arProjects[indexPath.row - 1].ProjectLevel - 2)))
                    }
                    cell.cns_prjTitle_left.constant = 15
                }
                
                cell.btnDownArrow.tag = indexPath.row - 1
                cell.btnRightArrow.tag = indexPath.row - 1
                cell.btnDownArrow.addTarget(self, action: #selector(CollapseProject), for: .touchUpInside)
                cell.btnRightArrow.addTarget(self, action: #selector(ExpandProject), for: .touchUpInside)
                
                return cell
            }
            else if(indexPath.section == 2)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "FlaggedListTblCell", for: indexPath) as! FlaggedListTblCell
                cell.selectionStyle = .none
                
                cell.lblTitle.text = self.arFlagged[indexPath.row - 1]
                 if(indexPath.row == 1)
                 {
                      cell.imgFlagIcon.image = UIImage(named: "icon_flag_red")
                 }
                 else if(indexPath.row == 2)
                 {
                       cell.imgFlagIcon.image = UIImage(named: "icon_flag_yellow")
                 }
                 else if(indexPath.row == 3)
                 {
                    cell.imgFlagIcon.image = UIImage(named: "icon_flag_blue")
                 }
                 else
                 {
                     cell.imgFlagIcon.image = UIImage(named: "icon_flag_gray")
                 }
                
                return cell
            }
            else if(indexPath.section == 5)
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ProjectsListTblCell", for: indexPath) as! ProjectsListTblCell
                cell.selectionStyle = .none
                
                cell.cns_TaskCount_right.constant = 15
                cell.lblTitle.text = self.arCompletedProjects[indexPath.row - 1].ProjectName
                cell.lblTaskCount.text = ""//String(self.arCompletedProjects[indexPath.row - 1].NoOfTasks)
                if(self.arCompletedProjects[indexPath.row - 1].ChildProjects.count == 0)
                {
                    cell.btnRightArrow.isHidden = true
                    cell.btnDownArrow.isHidden = true
                }
                else
                {
                    if(self.arCompletedProjects[indexPath.row - 1].ExpandedStatus == 0)
                    {
                        cell.btnDownArrow.isHidden = true
                        cell.btnRightArrow.isHidden = false
                        //setBackgroundImage(UIImage(named: "icon_right_arrow"), for: .normal)
                    }
                    else
                    {
                        cell.btnDownArrow.isHidden = false
                        cell.btnRightArrow.isHidden = true
                    }
                }
                
                cell.vwProjectIcon.backgroundColor = UIColor(hex: self.arCompletedProjects[indexPath.row - 1].ProjectColor)
               
                if(self.arCompletedProjects[indexPath.row - 1].ProjectLevel == 1)
                {
                   cell.cns_prjIcon_left.constant = 27
                   cell.cns_prjTitle_left.constant = 27
                }
                else
                {
                    if(self.arCompletedProjects[indexPath.row - 1].ProjectLevel == 2)
                    {
                        cell.cns_prjIcon_left.constant = 64
                    }
                    else
                    {
                        cell.cns_prjIcon_left.constant = CGFloat(64 + (10 * (self.arCompletedProjects[indexPath.row - 1].ProjectLevel - 2)) + (15 * (self.arCompletedProjects[indexPath.row - 1].ProjectLevel - 2)))
                    }
                    cell.cns_prjTitle_left.constant = 15
                }
                
                cell.btnDownArrow.tag = indexPath.row - 1
                cell.btnRightArrow.tag = indexPath.row - 1
                cell.btnDownArrow.addTarget(self, action: #selector(CollapseCompletedProject), for: .touchUpInside)
                cell.btnRightArrow.addTarget(self, action: #selector(ExpandCompletedProject), for: .touchUpInside)
                
                return cell
            }
            else
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "TagsListTblCell", for: indexPath) as! TagsListTblCell
                cell.selectionStyle = .none
                
                cell.lblTitle.text = AppDelegate.sharedDelegate().arDashboardTags[indexPath.row - 1].TagName
                return cell
            }
        }
       
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool
    {
        if(tableView == self.tblDashBoard)
        {
            if(indexPath.section == 4 && indexPath.row > 0)
            {
                return true
            }
            else
            {
                return false
            }
        }
        else
        {
            return false
        }
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]?
    {
        let editAction = UITableViewRowAction(style: .normal, title: "Edit") { action, index in
            print("Block")
            
            self.lblTagPopUpTitle.text = "Edit Tag"
            self.txtTagName.text = AppDelegate.sharedDelegate().arDashboardTags[index.row - 1].TagName
            self.EditDeleteTagSelectedIndex = index.row
            self.txtTagName.becomeFirstResponder()
            self.vw_HeaderDashboard.isUserInteractionEnabled = false
            self.vw_clearBG.isHidden = false
            self.view.addSubview(self.vw_AddTagContainer)
        }
        let deleteAction = UITableViewRowAction(style: .default, title: "Delete") { action, index in
            print("Delete")
          
            
            let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure to delete tag?", preferredStyle: .alert)
                  alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action) in
                    self.EditDeleteTagSelectedIndex = index.row
                    self.callDeleteTagService()
                  }))
            
            alert.addAction(UIAlertAction(title: "No", style: .default, handler: { (action) in
                            }))
            
            
           DispatchQueue.main.async {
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
        
        return [deleteAction, editAction]
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(indexPath.row == 0)
        {
            if(indexPath.section == 0)
            {
                let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
                vc.PrjName = "Inbox"
                vc.ListFor = "Inbox"
                self.navigationController?.pushViewController(vc, animated: false)
               // fatalError()
            }
            else if(indexPath.section == 3)
            {
                let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "ReviewListVC") as! ReviewListVC
                self.navigationController?.pushViewController(vc, animated: false)
            }
            else
            {
                let expandOption = (self.tblData[indexPath.section].2 == 0) ? 1 : 0
                self.tblData[indexPath.section] = (self.tblData[indexPath.section].0,self.tblData[indexPath.section].1,expandOption)
                self.tblDashBoard.reloadSections([indexPath.section], with: .none)
            }
        }
        else if(indexPath.section < 3)
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
            if(indexPath.section == 1)
            {
                vc.PrjName = self.arProjects[indexPath.row - 1].ProjectName
                vc.PrjId = self.arProjects[indexPath.row - 1].ProjectId
                vc.ListFor = "Projects"
                vc.status = self.arProjects[indexPath.row - 1].ProjectStatus
            }
            else
            {
                vc.PrjName = self.arFlagged[indexPath.row - 1]
                vc.PrjId = indexPath.row
                vc.ListFor = "Priority"
            }
            self.navigationController?.pushViewController(vc, animated: false)
        }
        else if(indexPath.section == 4)
        {
             let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
             vc.PrjName = AppDelegate.sharedDelegate().arDashboardTags[indexPath.row - 1].TagName
             vc.PrjId = AppDelegate.sharedDelegate().arDashboardTags[indexPath.row - 1].TagId
             vc.ListFor = "Tags"
             self.navigationController?.pushViewController(vc, animated: false)
        }
        else if(indexPath.section == 5)
        {
             let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TasksListVC") as! TasksListVC
             vc.PrjName = self.arCompletedProjects[indexPath.row - 1].ProjectName
             vc.PrjId = self.arCompletedProjects[indexPath.row - 1].ProjectId
             vc.ListFor = "Projects"
             vc.status = self.arCompletedProjects[indexPath.row - 1].ProjectStatus
             self.navigationController?.pushViewController(vc, animated: false)
        }
    }
    
    @objc func AddClicked(_ sender: UIButton)
    {
        if(sender.tag == 1)
        {
            let vc = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddProjectVC")
            self.navigationController?.pushViewController(vc, animated: false)
        }
        else if(sender.tag == 4)
        {
           self.lblTagPopUpTitle.text = "Add New Tag"
           self.txtTagName.text = ""
           self.EditDeleteTagSelectedIndex = 0
           self.txtTagName.becomeFirstResponder()
           self.vw_HeaderDashboard.isUserInteractionEnabled = false
           self.vw_clearBG.isHidden = false
           self.view.addSubview(self.vw_AddTagContainer)
        }
    }
    
    @objc func ExpandRow(_ sender: UIButton)
    {
        //(self.tblData[sender.tag].2 == 0) ? 1 : 0
        self.tblData[sender.tag] = (self.tblData[sender.tag].0,self.tblData[sender.tag].1,1)
        self.tblDashBoard.reloadSections([sender.tag], with: .none)
    }
    
    @objc func CollapseRow(_ sender: UIButton)
    {
        self.tblData[sender.tag] = (self.tblData[sender.tag].0,self.tblData[sender.tag].1,0)
        self.tblDashBoard.reloadSections([sender.tag], with: .none)
    }
    
    @objc func ExpandProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblDashBoard)
        if let indexPath = self.tblDashBoard.indexPathForRow(at: hitPoint), (self.tblData[1].2 == 1)
        {
            if((indexPath.section == 1) && self.arProjects[indexPath.row - 1].ChildProjects.count > 0)
            {
                self.arProjects[indexPath.row - 1].ExpandedStatus = 1
                let index = indexPath.row
                self.arProjects.insert(contentsOf:self.arProjects[indexPath.row - 1].ChildProjects, at: index)
                let indexPaths = (index + 1..<index + 1 + self.arProjects[indexPath.row - 1].ChildProjects.count).map({IndexPath(row: $0, section: 1)})
                self.tblDashBoard.insertRows(at: indexPaths, with: .none)
               // self.tblDashBoard.reloadRows(at: [IndexPath(row: indexPath.row, section: 1)], with: .none)
                self.tblDashBoard.reloadSections([1], with: .none)
            }
        }
        //if(self.tblData[1].2 == 1)
    }
    
    @objc func CollapseProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblDashBoard)
        if let indexPath = self.tblDashBoard.indexPathForRow(at: hitPoint), (self.tblData[1].2 == 1)
        {
            if(indexPath.section == 1)
            {
                let totalCount = self.arProjects.count
                self.removeChild(forProject: self.arProjects[indexPath.row - 1])
                let diff = totalCount - self.arProjects.count + 1
                let indexPaths = ((indexPath.row + 1)..<(indexPath.row + diff)).map({IndexPath(row: $0, section: 1)})
                self.tblDashBoard.deleteRows(at: indexPaths, with: .none)
                self.arProjects[indexPath.row - 1].ExpandedStatus = 0
                //self.tblDashBoard.reloadRows(at: [IndexPath(row: indexPath.row, section: 1)], with: .none)
                self.tblDashBoard.reloadSections([1], with: .none)
            }
        }
        //if(self.tblData[1].2 == 1)
    }
    
    @objc func ExpandCompletedProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblDashBoard)
        if let indexPath = self.tblDashBoard.indexPathForRow(at: hitPoint), (self.tblData[5].2 == 1)
        {
            if(indexPath.section == 5 && self.arCompletedProjects[indexPath.row - 1].ChildProjects.count > 0)
            {
                 self.arCompletedProjects[indexPath.row - 1].ExpandedStatus = 1
                 let index = indexPath.row
                 self.arCompletedProjects.insert(contentsOf:self.arCompletedProjects[indexPath.row - 1].ChildProjects, at: index)
                 let indexPaths = (index + 1..<index + 1 + self.arCompletedProjects[indexPath.row - 1].ChildProjects.count).map({IndexPath(row: $0, section: 5)})
                 self.tblDashBoard.insertRows(at: indexPaths, with: .none)
                 // self.tblDashBoard.reloadRows(at: [IndexPath(row: indexPath.row, section: 1)], with: .none)
                 self.tblDashBoard.reloadSections([5], with: .none)
            }
        }
        //if(self.tblData[5].2 == 1)
    }
   
    @objc func CollapseCompletedProject(_ sender: UIButton)
    {
        let hitPoint = (sender ).convert(CGPoint.zero, to: self.tblDashBoard)
        if let indexPath = self.tblDashBoard.indexPathForRow(at: hitPoint), (self.tblData[5].2 == 1)
        {
            if(indexPath.section == 5)
            {
                let totalCount = self.arCompletedProjects.count
                self.removeChildFromCompleted(forProject: self.arCompletedProjects[indexPath.row - 1])
                let diff = totalCount - self.arCompletedProjects.count + 1
                let indexPaths = ((indexPath.row + 1)..<(indexPath.row + diff)).map({IndexPath(row: $0, section: 5)})
                self.tblDashBoard.deleteRows(at: indexPaths, with: .none)
                self.arCompletedProjects[indexPath.row - 1].ExpandedStatus = 0
                //self.tblDashBoard.reloadRows(at: [IndexPath(row: indexPath.row, section: 1)], with: .none)
                self.tblDashBoard.reloadSections([5], with: .none)
            }
        }
        //if(self.tblData[5].2 == 1)
    }
    
    func removeChild(forProject prj: clsProject)
    {
        var ids = [Int]()
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty && (subprj.ExpandedStatus == 1) {
                removeChild(forProject: subprj)
            }
            ids.append(subprj.ProjectId)
            subprj.ExpandedStatus = 0
        }
        
//        let set2 = Set(ids)
//        self.arProjects = self.arProjects.filter { !set2.contains($0.ProjectId) }
        
        self.arProjects = self.arProjects.filter({ !ids.contains($0.ProjectId) })
    }
    
    func removeChildFromCompleted(forProject prj: clsProject)
    {
        var ids = [Int]()
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty && (subprj.ExpandedStatus == 1) {
                removeChild(forProject: subprj)
            }
            ids.append(subprj.ProjectId)
            subprj.ExpandedStatus = 0
        }
        
//        let set2 = Set(ids)
//        self.arProjects = self.arProjects.filter { !set2.contains($0.ProjectId) }
        
        self.arCompletedProjects = self.arCompletedProjects.filter({ !ids.contains($0.ProjectId) })
    }
    
    func UpdateTaskCount(forProject prj: clsProject, PrjId : Int, Operation : String, TaskCount : Int) {
            for subprj in prj.ChildProjects {
                
                if(subprj.ProjectId == PrjId)
                {
                    if(Operation == "")
                    {
                        subprj.NoOfTasks = TaskCount
                    }
                    else if(Operation == "plus")
                    {
                        subprj.NoOfTasks = subprj.NoOfTasks + 1
                    }
                    else if(Operation == "minus")
                    {
                        subprj.NoOfTasks = subprj.NoOfTasks - 1
                    }
                    break
                }
                else if !subprj.ChildProjects.isEmpty
                {
                    UpdateTaskCount(forProject: subprj, PrjId : PrjId, Operation : Operation, TaskCount : TaskCount)
                }
            }
    }
    
    func UpdateProjectStatus(forProject prj: clsProject, PrjId : Int, Status : Int)
    {
            for subprj in prj.ChildProjects
            {
                if(subprj.ProjectId == PrjId)
                {
                    subprj.ProjectStatus = Status
                    break
                }
                else if !subprj.ChildProjects.isEmpty
                {
                    UpdateProjectStatus(forProject: subprj, PrjId : PrjId, Status : Status)
                }
            }
    }
        
    func UpdateProjectName(forProject prj: clsProject, PrjId : Int, PrjName : String)
    {
            for subprj in prj.ChildProjects
            {
                if(subprj.ProjectId == PrjId)
                {
                    subprj.ProjectName = PrjName
                    break
                }
                else if !subprj.ChildProjects.isEmpty
                {
                    UpdateProjectName(forProject: subprj, PrjId : PrjId, PrjName : PrjName)
                }
            }
    }

    @objc func keyboardWillAppear(notification: NSNotification?)
    {
        guard let keyboardFrame = notification?.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
            return
        }

        if #available(iOS 11.0, *) {
            self.keyboardHeight = keyboardFrame.cgRectValue.height - self.view.safeAreaInsets.bottom
        } else {
            self.keyboardHeight = keyboardFrame.cgRectValue.height
        }
        
        if #available(iOS 11.0, *)
        {
            self.vw_AddTagContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddTagContainer.frame.size.height - self.keyboardHeight - self.view.safeAreaInsets.bottom , width: self.view.frame.size.width, height: self.vw_AddTagContainer.frame.size.height)
        }
        else
        {
            self.vw_AddTagContainer.frame = CGRect(x: 0, y: self.view.frame.size.height - self.vw_AddTagContainer.frame.size.height - self.keyboardHeight , width: self.view.frame.size.width, height: self.vw_AddTagContainer.frame.size.height)
        }
        // self.vw_containerAddTask.autoresizingMask = .flexibleHeight

        let path = UIBezierPath(roundedRect:self.vw_AddTagContainer.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_AddTagContainer.layer.mask = maskLayer
        
    }
    
    @objc func keyboardWillDisappear(notification: NSNotification?)
    {
       // tableViewBottomLayoutConstraint.constant = 0.0
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        return true
    }
    
    @IBAction func btnCloseClicked(_ sender: Any)
    {
      
    }
    
    @objc func AddTaskDone(notification : NSNotification)
    {
        let PrjId = notification.userInfo!["PrjId"] as! Int
       if(self.arProjects.map({ $0.ProjectId }).contains(PrjId))
       {
            self.arProjects.filter({ $0.ProjectId == PrjId }).forEach({ $0.NoOfTasks = $0.NoOfTasks + 1 })
            self.tblDashBoard.reloadSections([1], with: .none)
       }
       else
       {
           for Prj in self.arProjects
           {
               self.UpdateTaskCount(forProject: Prj, PrjId : PrjId, Operation : "plus", TaskCount: 0)
           }
       }
    }
    
    @objc func AddProjectDone(notification : NSNotification)
    {
        if(notification.userInfo!["ShowMsg"] as! Int == 1)
        {
            self.view.makeToast("Project Added Successfully.")
        }
         //self.showMessageAlert(message: "Project Added Successfully.")
          self.CallDashboardListService()
    }
    
    @objc func TaskCountUpdated(notification : NSNotification)
    {
         let TaskCount = notification.userInfo![PushNotificationKeysConstant.keyNoOfTasks] as! Int
//        if(notification.userInfo!["Decrement"] != nil)
//        {
            if(self.arProjects.map({ $0.ProjectId }).contains((notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as! Int)))
            {
                self.arProjects.filter({ $0.ProjectId == (notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as! Int) }).forEach({ $0.NoOfTasks =  TaskCount})
                self.tblDashBoard.reloadSections([1], with: .none)
            }
            else
            {
                for Prj in self.arProjects
                {
                    UpdateTaskCount(forProject: Prj, PrjId : (notification.userInfo![PushNotificationKeysConstant.keyFirstParentProjectId] as! Int), Operation : "", TaskCount: TaskCount)
                }
            }
        //}
        
//        if(notification.userInfo!["Increment"] != nil)
//        {
//            if(self.arProjects.map({ $0.ProjectId }).contains((notification.userInfo![PushNotificationKeysConstant.keyId] as! Int)))
//            {
//                self.arProjects.filter({ $0.ProjectId == (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int) }).forEach({ $0.NoOfTasks = $0.NoOfTasks + 1 })
//                self.tblDashBoard.reloadSections([1], with: .none)
//            }
//            else
//            {
//                for Prj in self.arProjects
//                {
//                    UpdateTaskCount(forProject: Prj, PrjId : (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int), Operation : "plus")
//                }
//            }
//        }
    }
    
    @objc func ProjectDeleted(notification : NSNotification)
    {
        self.CallDashboardListService()
    }
    
    @objc func RefreshNotificationCount(notification : NSNotification)
    {
        self.CallNotificationCountService()
    }
    
    @objc func ProjectNameEdited(notification : NSNotification)
    {
           if(self.arProjects.map({ $0.ProjectId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
           {
                self.arProjects.filter({ $0.ProjectId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int }).forEach({ $0.ProjectName = notification.userInfo![PushNotificationKeysConstant.keyName] as? String })
                self.tblDashBoard.reloadSections([1], with: .none)
           }
           else if(self.arCompletedProjects.map({ $0.ProjectId }).contains(notification.userInfo![PushNotificationKeysConstant.keyId] as? Int))
           {
                self.arCompletedProjects.filter({ $0.ProjectId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int }).forEach({ $0.ProjectName = notification.userInfo![PushNotificationKeysConstant.keyName] as? String })
                self.tblDashBoard.reloadSections([5], with: .none)
           }
           else
           {
               for Prj in self.arProjects
               {
                    self.UpdateProjectName(forProject: Prj, PrjId : (notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!, PrjName : (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)!)
               }
            
               for Prj in self.arCompletedProjects
               {
                     self.UpdateProjectName(forProject: Prj, PrjId : (notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)!, PrjName : (notification.userInfo![PushNotificationKeysConstant.keyName] as? String)!)
               }
           }
    }
    
    @objc func ProjectStatusChanged(notification : NSNotification)
    {
        if(notification.userInfo!["RefreshDashBoard"] != nil)
        {
            self.CallDashboardListService()
        }
        else
        {        
            if(self.arProjects.map({ $0.ProjectId }).contains((notification.userInfo![PushNotificationKeysConstant.keyId] as! Int)))
            {
                self.arProjects.filter({ $0.ProjectId == (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int) }).forEach({ $0.ProjectStatus = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as! Int) })
            }
            else
            {
                for Prj in self.arProjects
                {
                    UpdateProjectStatus(forProject: Prj, PrjId : (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int), Status : (notification.userInfo![PushNotificationKeysConstant.keyStatus] as! Int))
                }
            }
            
            self.arProjectsWithChildren.filter({ $0.ProjectId == (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int) }).forEach({ $0.ProjectStatus = (notification.userInfo![PushNotificationKeysConstant.keyStatus] as! Int) })
            
//            if((notification.userInfo![PushNotificationKeysConstant.keyStatus] as! Int) == 4 || (notification.userInfo![PushNotificationKeysConstant.keyStatus] as! Int) == 3)
//            {
//                let matchedIndx = AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.enumerated().filter({ $0.element.ProjectId == (notification.userInfo![PushNotificationKeysConstant.keyId] as! Int) }).map({ $0.offset })
//
//                if(matchedIndx.count > 0)
//                {
//                    AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.remove(at: matchedIndx[0])
//                }
//            }
        
            AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.removeAll()
            if(AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddTask]!.stringValue == PermissionTo.keyCreator)
                {
                   AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask = self.arProjectsWithChildren.filter({ $0.IsProjectCreator == 1 && $0.ProjectStatus != 3 && $0.ProjectStatus != 4})
                }
                else
                {
                    AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask = self.arProjectsWithChildren.filter({ $0.ProjectStatus != 3 && $0.ProjectStatus != 4 })
                }
            
        }
    }
    
    func CallListProjectsService()
    {
        //self.view.isUserInteractionEnabled = false
       // self.act_indicator.startAnimating()
       
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_projects_api, parameters: [ProjectListKey.keyType : "project"]) { (response) in
           
           //self.view.isUserInteractionEnabled = true
           //self.act_indicator.stopAnimating()
           
           if (response.error == nil)
           {
               if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
               {
                   print("success")
                   let AddTaskPrjList =  response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsProject.init)
                   
                   for prj in AddTaskPrjList
                   {
                       self.AddChildrenForAddTaskPrjList(forProject: prj)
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
    
    func CallNotificationCountService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
       
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.get_notification_count_api, parameters: nil) { (response) in
           
           self.view.isUserInteractionEnabled = true
           self.act_indicator.stopAnimating()
           
           if (response.error == nil)
           {
               if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
               {
                    var cnt =  response.result[MainResponseCodeConstant.keyCount].stringValue
                    //cnt = "0"
                    self.btnNotificationCount.isHidden = (cnt == "0") ? true : false
                    self.btnNotificationCount.setTitle(cnt, for: .normal)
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
    
    func CallDashboardListService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        print("api token is \(CommonUtility.shared.getAPIToken())")
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.dashboard_listing_api, parameters: nil) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
                        
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    var cnt =  response.result[MainResponseCodeConstant.keyNotificationList].stringValue
                    //cnt = "0"
                    self.btnNotificationCount.isHidden = (cnt == "0") ? true : false
                    self.btnNotificationCount.setTitle(cnt, for: .normal)
                    self.arProjects.removeAll()
                    self.arProjectsWithChildren.removeAll()
                    self.arProjects.append(contentsOf: response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsProject.init))
                    
                    for prj in self.arProjects
                    {
                        self.AddChildren(forProject: prj)
                    }
                    
                    self.tblDashBoard.reloadSections([1], with: .none)
                    
                    self.arCompletedProjects.removeAll()
                    self.arCompletedProjectsWithChildren.removeAll()
                    self.arCompletedProjects.append(contentsOf: response.result[MainResponseCodeConstant.keyCompletedProjectsList].arrayValue.compactMap(clsProject.init))
                   
                    for prj in self.arCompletedProjects
                    {
                        self.AddChildrenToCompleted(forProject: prj)
                    }
                   
                    self.tblDashBoard.reloadSections([5], with: .none)
                    
                    AppDelegate.sharedDelegate().arTags.removeAll()
                    AppDelegate.sharedDelegate().arTags.append(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.compactMap(clsTags.init))
                    AppDelegate.sharedDelegate().arDashboardTags.removeAll()
                    AppDelegate.sharedDelegate().arDashboardTags.append(contentsOf: response.result[MainResponseCodeConstant.keySiderBarTagsList].arrayValue.compactMap(clsTags.init))
                    self.tblDashBoard.reloadSections([4], with: .none)
                    
                    AppDelegate.sharedDelegate().LoggedInUserName = response.result[MainResponseCodeConstant.keyUserName].stringValue
                    
                    let permissions = response.result[MainResponseCodeConstant.keyPermission].dictionaryValue
                    AppDelegate.sharedDelegate().ProjectPermission = permissions[PermissionFor.keyProject]!.dictionaryValue
                    AppDelegate.sharedDelegate().SubProjectPermission = permissions[PermissionFor.keySubProject]!.dictionaryValue
                    AppDelegate.sharedDelegate().TaskPermission = permissions[PermissionFor.keyTask]!.dictionaryValue
                    
                    AppDelegate.sharedDelegate().arNotificationSettings = response.result[MainResponseCodeConstant.keyNotificationSettings].arrayValue.compactMap(clsNotificationOption.init)
                    
                    AppDelegate.sharedDelegate().arAllTimeZonesList = response.result[MainResponseCodeConstant.keyAllTimeZonesList].arrayValue.map({ $0.stringValue })
                    
                    AppDelegate.sharedDelegate().RemindViaEmail = response.result[MainResponseCodeConstant.keyEmailReminder].intValue
                    AppDelegate.sharedDelegate().RemindViaDesktopPush = response.result[MainResponseCodeConstant.keyDesktopNotiReminder].intValue
                    AppDelegate.sharedDelegate().RemindViaMobilePush = response.result[MainResponseCodeConstant.keyMobileNotiReminder].intValue
                    AppDelegate.sharedDelegate().DefaultReminderOption = response.result[MainResponseCodeConstant.keyDafultReminder].stringValue
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDefaultReminderSet), object: nil, userInfo: nil)
                    
                    AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.removeAll()
                if(AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddTask]!.stringValue == PermissionTo.keyCreator)
                    {
                       AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask = self.arProjectsWithChildren.filter({ $0.IsProjectCreator == 1 && $0.ProjectStatus != 3 && $0.ProjectStatus != 4})
                    }
                    else
                    {
                        AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask = self.arProjectsWithChildren.filter({ $0.ProjectStatus != 3 && $0.ProjectStatus != 4 })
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
               // self.lblErrorMessage.text = response.error!.localizedDescription
            }
        }
    }
    
    func callAddTagService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.add_tag_api, parameters: [AddEditTagKeys.keyTagName : self.txtTagName.text!]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    
                    AppDelegate.sharedDelegate().arTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.compactMap(clsTags.init), at: 0)
                    AppDelegate.sharedDelegate().arDashboardTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.compactMap(clsTags.init), at: 0)
                    self.tblDashBoard.reloadSections([4], with: .none)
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
    
    func callEditTagService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        let TGName = self.txtTagName.text!
        let TagId = AppDelegate.sharedDelegate().arDashboardTags[self.EditDeleteTagSelectedIndex - 1].TagId!
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.edit_tag_api, parameters: [AddEditTagKeys.keyTagId : TagId, AddEditTagKeys.keyTagName : self.txtTagName.text!]) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if(response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    // print("success")
                    if let idx = AppDelegate.sharedDelegate().arTags.firstIndex(where: { $0.TagId == TagId })
                    {
                        AppDelegate.sharedDelegate().arTags[idx].TagName = TGName
                    }
                    AppDelegate.sharedDelegate().arDashboardTags[self.EditDeleteTagSelectedIndex - 1].TagName = TGName
                    self.tblDashBoard.reloadRows(at: [IndexPath(row: self.EditDeleteTagSelectedIndex, section: 4)], with: .none)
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
    
    func callDeleteTagService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        let TagId = AppDelegate.sharedDelegate().arDashboardTags[self.EditDeleteTagSelectedIndex - 1].TagId!
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_tag_api, parameters: [AddEditTagKeys.keyTagId : TagId]) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    if let idx = AppDelegate.sharedDelegate().arTags.firstIndex(where: { $0.TagId == TagId })
                    {
                        AppDelegate.sharedDelegate().arTags.remove(at: idx)
                    }
                    AppDelegate.sharedDelegate().arDashboardTags.remove(at: self.EditDeleteTagSelectedIndex - 1)
                    self.tblDashBoard.reloadSections([4], with: .none)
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
    
    @IBAction func btnAddTagSubmit_Clicked(_ sender: Any)
    {
          if(self.txtTagName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
          {
              self.showMessageAlert(message: "Please enter Tag Name.")
          }
          else if(self.EditDeleteTagSelectedIndex == 0 && (AppDelegate.sharedDelegate().arTags.filter({ $0.TagName.lowercased() == self.txtTagName.text?.lowercased()}).count > 0))
          {
             self.showMessageAlert(message: "Tag already added.")
          }
          else if(self.EditDeleteTagSelectedIndex > 0 && ( self.txtTagName.text?.lowercased() != AppDelegate.sharedDelegate().arDashboardTags[self.EditDeleteTagSelectedIndex - 1].TagName.lowercased()) && (AppDelegate.sharedDelegate().arTags.filter({ $0.TagName.lowercased() == self.txtTagName.text?.lowercased()}).count > 0))
          {
               self.showMessageAlert(message: "Tag already added.")
          }
          else
          {
                if(self.EditDeleteTagSelectedIndex == 0)
                {
                     self.callAddTagService()
                }
                else
                {
                    self.callEditTagService()
                }
            
                self.vw_AddTagContainer.removeFromSuperview()
                self.vw_HeaderDashboard.isUserInteractionEnabled = true
                self.vw_clearBG.isHidden = true
                self.txtTagName.text = ""
          }
    }
      
    @IBAction func btnAddTagCancel_Clicked(_ sender: Any)
    {
        //self.btnAddTask.isHidden = false
        self.vw_AddTagContainer.removeFromSuperview()
        self.vw_HeaderDashboard.isUserInteractionEnabled = true
        self.vw_clearBG.isHidden = true
        self.txtTagName.text = ""
    }
}
