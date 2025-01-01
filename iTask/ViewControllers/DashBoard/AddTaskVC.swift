//
//  AddTaskVC.swift
//  iTask
//
//  Created by Intelli on 2020-05-13.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import MobileCoreServices
import FSCalendar
import TLPhotoPicker
import Photos
import SwiftyJSON

protocol AddTaskVCDelegate {
    func setInteractionAndBg(val : Bool, ApplyOnBaseView : Bool)
    func ShowHideActivityIndicator(type : String)
    func SetUserInteractionOfView(val : Bool)
    func NewTaskAddedSuccessfully(PrjId : Int)
}


class AddTaskVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIGestureRecognizerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate, TagListViewDelegate, FSCalendarDataSource, FSCalendarDelegate, UIPickerViewDelegate, UIPickerViewDataSource, TLPhotosPickerViewControllerDelegate {
        
    @IBOutlet weak var tblAddTaskDataSelection: UITableView!
    @IBOutlet weak var vw_AddTaskDataSelection: UIView!
    @IBOutlet var vw_containerAddTask: UIView!
    @IBOutlet weak var txtTaskName: UITextField!
    @IBOutlet var btnAddTask: UIButton!
    @IBOutlet weak var txtCommentView: UITextView!
    @IBOutlet var vw_CommentContainer: UIView!
    @IBOutlet var tagsView: TagListView!
    @IBOutlet var vw_tg_height: NSLayoutConstraint!
    @IBOutlet var vw_CRadiusView: UIView!
    @IBOutlet weak var calendar: FSCalendar!
    @IBOutlet var vw_CalendarContainer: UIView!
    @IBOutlet var cns_txtTaskName_height: NSLayoutConstraint!
    @IBOutlet var cns_calendarButton_height: NSLayoutConstraint!
    @IBOutlet var cns_add_task_icons_height: NSLayoutConstraint!
    @IBOutlet var cns_add_task_icons_container_height: NSLayoutConstraint!
    @IBOutlet var cns_add_task_member_icon_width: NSLayoutConstraint!
    @IBOutlet var vw_ScheduleReptRemndContainer: UIView!
    @IBOutlet weak var pck_ScheduleReptRemnd: UIPickerView!
    @IBOutlet var vw_clearScheduleBG: UIView!
    @IBOutlet var cns_schedule_custom_height: NSLayoutConstraint!
    @IBOutlet var vw_ScheduleTimeContainer: UIView!
    @IBOutlet var cns_SchRptRmndCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeCancelButton_height: NSLayoutConstraint!
    @IBOutlet var cns_SchTimeRemoveCancelButton_height: NSLayoutConstraint!
    @IBOutlet var dtPicker : UIDatePicker!
    @IBOutlet var vw_schTimeWithRemove : UIView!
    
    var delegate:AddTaskVCDelegate?
    var keyboardHeight: CGFloat = 256.0
    var selectedFunction = ""
    var selectedFunctionDataHeight = 0.0
    var arMembers : [(String, String)] = []
    var DefaultTblHeight = 0.0
    var selectedProjectId = 0
    var selectedFlag = 1
    var selectedTags : [String] = []
    var SelectedMembers : [String] = []
    var SelectedMemberEmails : [String] = []
    var arComments : [String] = []
    let imagePicker = UIImagePickerController()
    var container_spacing : CGFloat = 87.0
    var selectedDate : Date = Date()
    var ActualSelectedDate : Date = Date()
    var ScheduleReptRemndSelection : String = ""
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    var selectedTime : String = ""
    var isTimeSelected = false
    var ActualSelectedTime : String = ""
    let customImagePicker = CustomPhotoPickerViewController()
    var selectedAssets = [PHAsset]()
    var CapturedImages : [Data] = []
    var SelectedImages : [Data] = []
    var CapturedVideos : [URL] = []
    var CapturedVidThumbs : [UIImage] = []
    var SelectedVideos : [URL] = []
    var SelectedOriginalVideos : [URL] = []
    var SelectedVidThumbs : [UIImage] = []
    var SelectedDocuments : [URL] = []
    let maximumAllowedAttachments = 7
    let MessageMaximumAttachments = "Maximum 7 attachments can be added."
    let MessageMaximumFileSize = "Total Attachments size must be less than 30 MB."
    let MaxTotalUploadFilesSizeInMB = 30.0
    var TotalAddedSize = 0.0
    var arAttachmentMappingContainer : [(String,String)] = []
    var selectedReminderOption = ""
    var selectedRepeatOption = ""
    var ActualSelectedReminderOption = ""
    var ActualSelectedRepeatOption = ""
    var CustomSelectedText = ""
    var SelectedImageNames : [String] = []
    var SelectedVideoNames : [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()

          if(UIDevice.current.userInterfaceIdiom == .pad)
          {
              self.cns_txtTaskName_height.constant = 45
              self.cns_calendarButton_height.constant = 40
              self.cns_add_task_icons_container_height.constant = 60
              self.cns_add_task_icons_height.constant = 32
              self.container_spacing = 107.0
              self.cns_add_task_member_icon_width.constant = 26.0
              self.cns_SchRptRmndCancelButton_height.constant  = 40
              self.cns_SchTimeCancelButton_height.constant  = 40
              self.cns_SchTimeRemoveCancelButton_height.constant = 40
          }
        
        self.vw_clearScheduleBG.isHidden = true
        self.DefaultTblHeight = Double(self.vw_AddTaskDataSelection.frame.size.height)
        self.imagePicker.delegate = self
        self.customImagePicker.delegate = self
        var configure = TLPhotosPickerConfigure()
        configure.numberOfColumn = 3
        configure.maxSelectedAssets = 7
        customImagePicker.configure = configure
        
        
          self.calendar.dataSource = self
          self.calendar.delegate = self
          self.calendar.scrollDirection = .vertical
          self.calendar.allowsMultipleSelection = false
          self.calendar.appearance.weekdayTextColor = UIColor.ColorCodes.themeBlkColor
          self.calendar.appearance.headerTitleColor = UIColor.ColorCodes.themeBlkColor
          calendar.appearance.selectionColor = UIColor.ColorCodes.themeGoColor
          calendar.appearance.titleTodayColor = UIColor.ColorCodes.themeGoColor
          calendar.appearance.todayColor = .white
          calendar.appearance.titleFont = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21.0)! : UIFont(name: "Helvetica", size: 16.0)!
          calendar.appearance.headerTitleFont = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 21.0)! : UIFont(name: "Helvetica-Bold", size: 16.0)!
          calendar.appearance.weekdayFont = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21.0)! : UIFont(name: "Helvetica", size: 16.0)!
          
          self.tagsView.tagBackgroundColor = .black
          self.tagsView.cornerRadius = 4
          self.tagsView.paddingY = 6
          self.tagsView.paddingX = 6
          self.tagsView.marginY = 10
          self.tagsView.marginX = 7
          self.tagsView.textColor = .white
          self.tagsView.textFont  = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22.0)! : UIFont(name: "Helvetica", size: 17.0)!
          
          self.txtTaskName.attributedPlaceholder = NSAttributedString(string: "e.g., Pastries for brunch on Saturday",
                                                                      attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.txtaddTaskColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)])
          
          self.tblAddTaskDataSelection.register(UINib(nibName: "AddTaskListingTblCell", bundle: nil), forCellReuseIdentifier: "AddTaskListingTblCell")
          self.tblAddTaskDataSelection.register(UINib(nibName: "ContactListingTblCell", bundle: nil), forCellReuseIdentifier: "ContactListingTblCell")
          self.tblAddTaskDataSelection.register(UINib(nibName: "AddTaskProjectsListingTblCell", bundle: nil), forCellReuseIdentifier: "AddTaskProjectsListingTblCell")
        
        NotificationCenter.default.addObserver(self, selector: #selector(RepeatCustomSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRepeatCustomSelection), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(DefaultReminderSet), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyDefaultReminderSet), object: nil)
           
        // Do any additional setup after loading the view.
    }
    
    @objc func DefaultReminderSet(notification : NSNotification)
    {
        self.ActualSelectedReminderOption = AppDelegate.sharedDelegate().DefaultReminderOption
    }
    
    func selectProjectByDefault(ProjectName : String, ProjectId : Int)
    {
        self.tagsView.addTag(ProjectName, image: UIImage(named: "icon_projects_list_padding")).onTap = { tagView in
                           print("tagview text is \(tagView.title(for: .normal)!)")
                           
                           self.tagsView.tagViews.filter({ $0.image(for: .normal) == UIImage(named: "icon_assign_task_padding") }).forEach({ self.tagsView.removeTagView($0) })
                           
                           self.selectedProjectId = 0
                           self.SelectedMembers.removeAll()
                           self.SelectedMemberEmails.removeAll()
                           self.arMembers.removeAll()
                           self.tagsView.removeTagView(tagView)
                           
                           if(self.selectedFunction == "members")
                           {
                               self.removeAddTaskListingView()
                           }
                           
                           self.setTagContainerFrame()
                       }
                       
                       self.SelectedMembers.removeAll()
                       self.SelectedMemberEmails.removeAll()
                       self.arMembers.removeAll()
                       self.selectedProjectId = ProjectId
                       self.CallListProjectMembersService()

                       self.setTagContainerFrame()
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
          super.viewWillAppear(animated)
          
          // CommonUtility.shared.setStatusBarAppearance()
          
          IQKeyboardManager.shared.enable = false
          IQKeyboardManager.shared.enableAutoToolbar = false
          NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillAppear(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
      }
    
    override func viewWillDisappear(_ animated: Bool)
    {
        super.viewWillDisappear(animated)
        
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        NotificationCenter.default.removeObserver(self, name:  UIResponder.keyboardWillShowNotification, object: nil)
    }
    
    @objc
    func keyboardWillAppear(notification: NSNotification?) {
        
        guard let keyboardFrame = notification?.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
            return
        }

        if #available(iOS 11.0, *) {
            self.keyboardHeight = keyboardFrame.cgRectValue.height - self.view.safeAreaInsets.bottom
        } else {
            self.keyboardHeight = keyboardFrame.cgRectValue.height
        }

        if(self.txtTaskName.isFirstResponder)
        {
            if #available(iOS 11.0, *) {
                self.vw_containerAddTask.frame = CGRect(x: 0, y: self.parent!.view.frame.size.height - self.vw_containerAddTask.frame.size.height - self.keyboardHeight - self.parent!.view.safeAreaInsets.bottom , width: self.parent!.view.frame.size.width, height: self.vw_containerAddTask.frame.size.height)
            } else {
                self.vw_containerAddTask.frame = CGRect(x: 0, y: self.parent!.view.frame.size.height - self.vw_containerAddTask.frame.size.height - self.keyboardHeight , width: self.parent!.view.frame.size.width, height: self.vw_containerAddTask.frame.size.height)
            }
            self.setvw_containerAddTaskMask()
        }
       // self.vw_containerAddTask.autoresizingMask = .flexibleHeight
    }
    
    func OpenAddTaskView()
    {
        self.txtTaskName.becomeFirstResponder()
        self.parent!.view.addSubview(self.vw_containerAddTask)
        delegate?.setInteractionAndBg(val : false, ApplyOnBaseView: false)
        self.btnAddTask.isHidden = true
    }
    
    @IBAction func btnAddTask_Clicked(_ sender: Any)
    {
        self.OpenAddTaskView()
    }

     func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
     {
         if(self.selectedFunction == "flags")
         {
             return AppDelegate.sharedDelegate().arFlagged.count
         }
         else if(self.selectedFunction == "tags")
         {
             return AppDelegate.sharedDelegate().arTags.count
         }
         else if(self.selectedFunction == "members")
         {
             return self.arMembers.count
         }
         else if(self.selectedFunction == "projects")
         {
             return AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.count
         }
         else
         {
             return 0
         }
     }
     
     func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
           return 44.0
     }
     
     func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
     {
         if(self.selectedFunction == "members")
         {
             let cell = tableView.dequeueReusableCell(withIdentifier: "ContactListingTblCell", for: indexPath) as! ContactListingTblCell
             cell.selectionStyle = .none
             cell.lblTitle.text = self.arMembers[indexPath.row].0
             cell.vw_seperator.isHidden = true
             return cell
         }
         else if(self.selectedFunction == "projects")
         {
             let cell = tableView.dequeueReusableCell(withIdentifier: "AddTaskProjectsListingTblCell", for: indexPath) as! AddTaskProjectsListingTblCell
             cell.selectionStyle = .none
             
             let PrObj = AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask[indexPath.row]
             
             cell.lblTitle.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
             cell.lblTitle.text = PrObj.ProjectName
             cell.vwProjectIcon.backgroundColor = UIColor(hex: PrObj.ProjectColor)
             if(PrObj.ProjectLevel == 1)
             {
                 cell.cns_prjIcon_left.constant = 18
                 cell.cns_prjTitle_left.constant = 18
             }
             else
             {
                 if(PrObj.ProjectLevel == 2)
                 {
                     cell.cns_prjIcon_left.constant = 46
                 }
                 else
                 {
                     cell.cns_prjIcon_left.constant = CGFloat(46 + (10 * (PrObj.ProjectLevel - 2)) + (15 * (PrObj.ProjectLevel - 2)))
                 }
                 cell.cns_prjTitle_left.constant = 15
             }
             
             return cell
         }
         else
         {
             let cell = tableView.dequeueReusableCell(withIdentifier: "AddTaskListingTblCell", for: indexPath) as! AddTaskListingTblCell
             cell.selectionStyle = .none
      
             if(self.selectedFunction == "flags")
             {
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
             }
             else if(self.selectedFunction == "tags")
             {
                cell.lblTitle.text = AppDelegate.sharedDelegate().arTags[indexPath.row].TagName
                cell.imgIcon.image = UIImage(named: "icon_list_tags")
             }
             
             return cell
         }
     }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if(self.selectedFunction == "flags")
        {
            self.removeAddTaskListingView()
            
            for tg in self.tagsView.tagViews
            {
                if(tg.image(for: .normal) == UIImage(named: "icon_flag_padding"))
                {
                    self.tagsView.removeTagView(tg)
                    //tg.setTitle(self.arFlagged[indexPath.row], for: .normal)
                    break;
                }
            }
            
            self.tagsView.addTag(AppDelegate.sharedDelegate().arFlagged[indexPath.row], image: UIImage(named: "icon_flag_padding")).onTap = { tagView in
                print("tagview text is \(tagView.title(for: .normal)!)")
                self.selectedFlag = 1
                self.tagsView.removeTagView(tagView)
                self.setTagContainerFrame()
            }
            self.selectedFlag = indexPath.row + 1
            
            self.setTagContainerFrame()
          
        }
        else if(self.selectedFunction == "tags")
        {
            self.removeAddTaskListingView()
            
            if(!self.selectedTags.contains(AppDelegate.sharedDelegate().arTags[indexPath.row].TagName))
            {
            
                self.tagsView.addTag(AppDelegate.sharedDelegate().arTags[indexPath.row].TagName, image: UIImage(named: "icon_tag_padding")).onTap = { tagView in
                    print("tagview text is \(tagView.title(for: .normal)!)")
                    if(self.selectedTags.contains(AppDelegate.sharedDelegate().arTags[indexPath.row].TagName))
                    {
                        self.selectedTags.remove(at: self.selectedTags.firstIndex(of: AppDelegate.sharedDelegate().arTags[indexPath.row].TagName)!)
                        
                    }
                    self.tagsView.removeTagView(tagView)
                    self.setTagContainerFrame()
                }
                self.selectedTags.append(AppDelegate.sharedDelegate().arTags[indexPath.row].TagName)
                self.setTagContainerFrame()
            }
        }
        else if(self.selectedFunction == "members")
        {
            self.removeAddTaskListingView()
            
            if(!self.SelectedMembers.contains(self.arMembers[indexPath.row].0))
            {
                self.tagsView.addTag(self.arMembers[indexPath.row].0, image: UIImage(named: "icon_assign_task_padding")).onTap = { tagView in
                    print("tagview text is \(tagView.title(for: .normal)!)")
                    if(self.SelectedMembers.contains(self.arMembers[indexPath.row].0))
                    {
                        let idx = self.SelectedMembers.firstIndex(of: self.arMembers[indexPath.row].0)!
                        self.SelectedMembers.remove(at: idx)
                        self.SelectedMemberEmails.remove(at: idx)
                    }
                    self.tagsView.removeTagView(tagView)
                    self.setTagContainerFrame()
                }
                self.SelectedMembers.append(self.arMembers[indexPath.row].0)
                self.SelectedMemberEmails.append(self.arMembers[indexPath.row].1)
            
               self.setTagContainerFrame()
            }
        }
        else if(self.selectedFunction == "projects")
        {
            self.removeAddTaskListingView()
            
            if(self.selectedProjectId != AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask[indexPath.row].ProjectId)
            {
                for tg in self.tagsView.tagViews
                {
                    if(tg.image(for: .normal) == UIImage(named: "icon_projects_list_padding") || tg.image(for: .normal) == UIImage(named: "icon_assign_task_padding"))
                    {
                        self.tagsView.removeTagView(tg)
                        //tg.setTitle(self.arProjectsWithChildren[indexPath.row].ProjectName, for: .normal)
                        //break;
                    }
                }
                self.tagsView.addTag(AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask[indexPath.row].ProjectName, image: UIImage(named: "icon_projects_list_padding")).onTap = { tagView in
                    print("tagview text is \(tagView.title(for: .normal)!)")
                    
                    self.tagsView.tagViews.filter({ $0.image(for: .normal) == UIImage(named: "icon_assign_task_padding") }).forEach({ self.tagsView.removeTagView($0) })
                    
                    self.selectedProjectId = 0
                    self.SelectedMembers.removeAll()
                    self.SelectedMemberEmails.removeAll()
                    self.arMembers.removeAll()
                    self.tagsView.removeTagView(tagView)
                    
                    if(self.selectedFunction == "members")
                    {
                        self.removeAddTaskListingView()
                    }
                    
                    self.setTagContainerFrame()
                }
                
                self.SelectedMembers.removeAll()
                self.SelectedMemberEmails.removeAll()
                self.arMembers.removeAll()
                self.selectedProjectId = AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask[indexPath.row].ProjectId
                self.CallListProjectMembersService()

                self.setTagContainerFrame()
            }
        }
    }
    
    @IBAction func btnSubmit_Clicked(_ sender: Any)
    {
        
       if(self.txtTaskName.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
       {
           self.showMessageAlert(message: "Please enter Task Name.")
       }
       else if(self.TotalAddedSize > self.MaxTotalUploadFilesSizeInMB)
       {
           self.showMessageAlert(message: self.MessageMaximumFileSize)
       }
       else
       {
           delegate?.SetUserInteractionOfView(val: false)
           delegate?.ShowHideActivityIndicator(type: "show")
           self.CallAddTaskService()
       }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if(textField == self.txtTaskName)
        {
            self.btnAddTask.isHidden = false
            self.vw_containerAddTask.removeFromSuperview()
            delegate?.setInteractionAndBg(val : true, ApplyOnBaseView: false)
            self.vw_AddTaskDataSelection.layer.mask = nil
            self.vw_AddTaskDataSelection.removeFromSuperview()
            
//            self.txtTaskName.text = ""
//            self.tagsView.removeAllTags()
//            self.setTagContainerFrame()
        }
        return true
    }
        
    @IBAction func btnScheduleClicked(_ sender: Any)
    {
        if(self.ActualSelectedTime.count > 0)
        {
            self.isTimeSelected = true
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat =  "hh:mm a"

            let date = dateFormatter.date(from: self.ActualSelectedTime)

            self.dtPicker.date = date!
        }
        else
        {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "hh:mm a"
                // again convert your date to string
                let cTime = dateFormatter.string(from: Date())

                let date = dateFormatter.date(from: cTime)

                self.dtPicker.date = date!
        }
        
        if(self.ActualSelectedReminderOption.count > 0)
        {
             self.selectedReminderOption = self.ActualSelectedReminderOption
        }
        
        if(self.ActualSelectedRepeatOption.count > 0)
        {
             self.selectedRepeatOption = self.ActualSelectedRepeatOption
        }
               
        self.calendar.pagingEnabled = true;
        self.calendar.select(self.ActualSelectedDate, scrollToDate: true)
        //let indexPath = self.calendar.calculator.indexPath(for: self.ActualSelectedDate)!
        //self.calendar.collectionView.scrollToItem(at: indexPath, at: .centeredVertically, animated: false)
        self.calendar.pagingEnabled = false;
                
        self.selectedFunction = "schedule"
        if(self.parent!.view.subviews.contains(self.vw_AddTaskDataSelection))
        {
            self.removeAddTaskListingView()
        }
        self.txtTaskName.resignFirstResponder()
        let wd = UIScreen.main.bounds.size.width
        //(wd - self.vw_CommentContainer.frame.size.width)/2
        self.vw_CalendarContainer.frame = CGRect(x: 0, y: (UIScreen.main.bounds.size.height - self.vw_CalendarContainer.frame.size.height), width: wd, height: self.vw_CalendarContainer.frame.size.height)
        self.parent!.view.addSubview(self.vw_CalendarContainer)
        self.vw_containerAddTask.isHidden = true
        
        let path = UIBezierPath(roundedRect:self.vw_CalendarContainer.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_CalendarContainer.layer.mask = maskLayer
       // self.vw_containerAddTask.isUserInteractionEnabled = false
    }
    
    @IBAction func btnProjectsClicked(_ sender: Any)
    {
        self.selectedFunction = "projects"
        self.selectedFunctionDataHeight = 44.0 * Double(AppDelegate.sharedDelegate().arProjectsWithChildrenForAddTask.count)
        self.setAddTaskListingTblFrame()
        self.parent!.view.addSubview(self.vw_AddTaskDataSelection)
        self.setAddTaskListingTblMask()
        self.tblAddTaskDataSelection.reloadData()
        self.vw_CRadiusView.layer.mask = nil
    }
    
    @IBAction func btnTagsClicked(_ sender: Any)
    {
        self.selectedFunction = "tags"
        self.selectedFunctionDataHeight = 44.0 * Double(AppDelegate.sharedDelegate().arTags.count)
        self.setAddTaskListingTblFrame()
        self.parent!.view.addSubview(self.vw_AddTaskDataSelection)
        self.setAddTaskListingTblMask()
        self.tblAddTaskDataSelection.reloadData()
        self.vw_CRadiusView.layer.mask = nil
     
    }
    
    @IBAction func btnFlagsClicked(_ sender: Any)
    {
        self.selectedFunction = "flags"
        self.selectedFunctionDataHeight = 44.0 * Double(AppDelegate.sharedDelegate().arFlagged.count)
        self.setAddTaskListingTblFrame()
        self.parent!.view.addSubview(self.vw_AddTaskDataSelection)
        self.setAddTaskListingTblMask()
        self.tblAddTaskDataSelection.reloadData()
        self.vw_CRadiusView.layer.mask = nil
    }
    
    @IBAction func btnMembersClicked(_ sender: Any)
    {
        if(self.selectedProjectId == 0)
        {
            self.parent!.view.makeToast("Please Select Project First.", point: CGPoint(x: self.parent!.view.frame.size.width/2, y: self.vw_containerAddTask.frame.origin.y - 70), title: nil, image: nil, completion: nil)
        }
        else
        {
            self.selectedFunction = "members"
            self.selectedFunctionDataHeight = 44.0 * Double(self.arMembers.count)
            self.setAddTaskListingTblFrame()
            self.parent!.view.addSubview(self.vw_AddTaskDataSelection)
            self.setAddTaskListingTblMask()
            self.tblAddTaskDataSelection.reloadData()
            self.vw_CRadiusView.layer.mask = nil
        }
    }
    
    @IBAction func btnCommentsClicked(_ sender: Any)
    {
        self.selectedFunction = "comments"
        if(self.parent!.view.subviews.contains(self.vw_AddTaskDataSelection))
        {
            self.removeAddTaskListingView()
        }
        self.txtCommentView.becomeFirstResponder()
        
        let wd = UIScreen.main.bounds.size.width
        //(wd - self.vw_CommentContainer.frame.size.width)/2
        self.vw_CommentContainer.frame = CGRect(x: 30, y: 150, width: wd-60, height: self.vw_CommentContainer.frame.size.height)
        self.parent!.view.addSubview(self.vw_CommentContainer)
        self.vw_containerAddTask.isUserInteractionEnabled = false
    }
    
    @IBAction func btnAttachmentClicked(_ sender: Any)
    {
        var currentCount = 0
        for tg in self.tagsView.tagViews
        {
            if(tg.image(for: .normal) == UIImage(named: "icon_attachment_padding"))
            {
               //tg.setTitle("\(Int(tg.title(for: .normal)!)! + 1)", for: .normal)
               currentCount = Int(tg.title(for: .normal)!)!
               break;
            }
        }
        
        if(currentCount == 7)
        {
             self.showMessageAlert(message: self.MessageMaximumAttachments)
             return
        }
        
        self.selectedFunction = "documents"
        if(self.parent!.view.subviews.contains(self.vw_AddTaskDataSelection))
        {
            self.removeAddTaskListingView()
        }
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        let cmAction  = UIAlertAction(title: "Camera", style: .default , handler:{ (UIAlertAction)in
               
               if (UIImagePickerController.isSourceTypeAvailable(.camera))
               {
                   self.imagePicker.allowsEditing = false
                   self.imagePicker.sourceType = .camera
                   self.imagePicker.mediaTypes = [kUTTypeImage, kUTTypeMovie] as [String]
                   self.present(self.imagePicker, animated: true, completion: nil)
               }
           })
        
        alert.addAction(cmAction)
        
        alert.addAction(UIAlertAction(title: "Photo & Video Library", style: .default , handler:{ (UIAlertAction)in
        
             self.customImagePicker.selectedAssets.removeAll()
             self.customImagePicker.reloadCollectionView()
             
             if(currentCount > 0)
             {
                 self.customImagePicker.configure.maxSelectedAssets = (7 - currentCount)
             }
             else
             {
                 self.customImagePicker.configure.maxSelectedAssets = 7
             }
                         
             self.present(self.customImagePicker, animated: true, completion: nil)
        }))
        
        alert.addAction(UIAlertAction(title: "Document", style: .default , handler:{ (UIAlertAction)in
           let importMenu = UIDocumentPickerViewController(documentTypes: [String(kUTTypePDF),String(kUTTypeSpreadsheet),String(kUTTypePresentation),String((kUTTypeZipArchive)), String(kUTTypeText), String(kUTTypeCommaSeparatedText),String(kUTTypeRTF),String(kUTTypeJSON),String(kUTTypeHTML),String(kUTTypeXML),String(kUTTypeAudiovisualContent),String(kUTTypeMovie),String(kUTTypeVideo),String(kUTTypeAudio),String(kUTTypeQuickTimeMovie),String(kUTTypeMPEG),String(kUTTypeMP3),String(kUTTypeMPEG4),String(kUTTypeAVIMovie),String(kUTTypeMIDIAudio),"com.microsoft.word.doc","org.openxmlformats.wordprocessingml.document"], in: .import)
            importMenu.delegate = self
            importMenu.modalPresentationStyle = .formSheet
            if #available(iOS 11.0, *) {
                       importMenu.allowsMultipleSelection = true
            }
            self.present(importMenu, animated: true, completion: nil)

        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
            print("User click Dismiss button")
        }))
        
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = self.parent!.view
            popoverController.sourceRect = CGRect(x: self.parent!.view.bounds.midX, y: self.parent!.view.bounds.midY, width: 0, height: 0)
            popoverController.permittedArrowDirections = []
        }
        
        let rootViewController: UIViewController =
            UIApplication.shared.windows.last!.rootViewController!
        
        rootViewController.present(alert, animated: true, completion: {
            print("completion block")
            
        })
        
    }
    
    func setAddTaskListingTblFrame()
    {
        var hgt : CGFloat = CGFloat(self.DefaultTblHeight)
        if(self.selectedFunctionDataHeight < self.DefaultTblHeight)
        {
            hgt = CGFloat(self.selectedFunctionDataHeight)
        }
         self.vw_AddTaskDataSelection.frame = CGRect(x: 0, y:  self.vw_containerAddTask.frame.origin.y - hgt, width: UIScreen.main.bounds.size.width, height: hgt)

    }
    
    func setTagContainerFrame()
    {
        var frm = self.vw_containerAddTask.frame
        var tagvw_height = self.tagsView.intrinsicContentSize.height
        if(!(tagvw_height > 0))
        {
            tagvw_height = 30
        }
        if #available(iOS 11.0, *) {
            frm.origin.y = self.parent!.view.frame.size.height - (tagvw_height + self.container_spacing) - self.keyboardHeight - self.view.safeAreaInsets.bottom
        } else {
             frm.origin.y = self.parent!.view.frame.size.height - (tagvw_height + self.container_spacing) - self.keyboardHeight
        }

        frm.size.height = tagvw_height + self.container_spacing

        self.vw_containerAddTask.frame = frm
    }
    
    func setAddTaskListingTblMask()
    {
        let path = UIBezierPath(roundedRect:self.vw_AddTaskDataSelection.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_AddTaskDataSelection.layer.mask = maskLayer
    }
    
    func setvw_containerAddTaskMask()
    {
        let path = UIBezierPath(roundedRect:self.vw_containerAddTask.bounds, byRoundingCorners:[.topLeft, .topRight], cornerRadii: CGSize(width: 10, height: 10))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        self.vw_CRadiusView.layer.mask = maskLayer
    }
    
    func removeAddTaskListingView()
    {
        self.vw_AddTaskDataSelection.layer.mask = nil
        self.setvw_containerAddTaskMask()
        self.vw_AddTaskDataSelection.removeFromSuperview()
    }
    
    func hideAddTaskView()
    {
        if(self.parent!.view.subviews.contains(self.vw_CommentContainer))
        {
            self.cancelComment()
        }
        else if(self.parent!.view.subviews.contains(self.vw_CalendarContainer))
        {
            if(self.parent!.view.subviews.contains(self.vw_ScheduleTimeContainer))
            {
                self.vw_clearScheduleBG.isHidden = true
                self.vw_CalendarContainer.isUserInteractionEnabled = true
                self.vw_ScheduleTimeContainer.removeFromSuperview()
            }
            else if(self.parent!.view.subviews.contains(self.vw_ScheduleReptRemndContainer))
            {
                 self.vw_clearScheduleBG.isHidden = true
                 self.vw_CalendarContainer.isUserInteractionEnabled = true
                 self.vw_ScheduleReptRemndContainer.removeFromSuperview()
            }           
            else
            {
                self.cancelSchedule()
            }
        }
        else
        {
             self.btnAddTask.isHidden = false
              self.vw_containerAddTask.removeFromSuperview()
              delegate?.setInteractionAndBg(val : true, ApplyOnBaseView: false)
              self.vw_AddTaskDataSelection.layer.mask = nil
              self.vw_AddTaskDataSelection.removeFromSuperview()
              
        }
    }
    
    @IBAction func ClickedOnBg(_ sender: UIPanGestureRecognizer)
    {
        self.removeAddTaskListingView()
    }
    
    @IBAction func btnDoneCommentClicked(_ sender: Any)
    {
          self.arComments.append(self.txtCommentView.text)
          self.vw_containerAddTask.isUserInteractionEnabled = true
          self.txtTaskName.becomeFirstResponder()
          self.vw_CommentContainer.removeFromSuperview()
          self.txtCommentView.text = ""
        
        var isFirstComment = true
        for tg in self.tagsView.tagViews
        {
            if(tg.image(for: .normal) == UIImage(named: "icon_comment_padding"))
            {
               tg.setTitle("\(self.arComments.count)", for: .normal)
               isFirstComment = false
               break;
            }
        }
        
        if(isFirstComment)
        {
            self.tagsView.addTag("1", image: UIImage(named: "icon_comment_padding")).onTap = { tagView in
                print("tagview text is \(tagView.title(for: .normal)!)")
                self.arComments.removeAll()
                self.tagsView.removeTagView(tagView)
                self.setTagContainerFrame()
            }
        }
        
        self.setTagContainerFrame()
    }
    
    @IBAction func btnCancelCommentClicked(_ sender: Any)
    {
        self.cancelComment()
    }
    
    func cancelComment()
    {
        self.vw_containerAddTask.isUserInteractionEnabled = true
        self.txtTaskName.becomeFirstResponder()
        self.vw_CommentContainer.removeFromSuperview()
        self.txtCommentView.text = ""
    }
        
    @IBAction func btnDoneScheduleClicked(_ sender: Any)
    {
        self.vw_containerAddTask.isHidden = false
        self.txtTaskName.becomeFirstResponder()
        self.vw_CalendarContainer.removeFromSuperview()
        self.ActualSelectedDate = self.selectedDate
        let formatter = DateFormatter()
        // initially set the format based on your datepicker date / server String
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let myString = formatter.string(from: self.selectedDate) // string purpose I add here
        // convert your string to date
        let yourDate = formatter.date(from: myString)
        //then again set the date format whhich type of output you need
        formatter.dateFormat = "dd MMM YYYY"
        // again convert your date to string
        var myStringafd = formatter.string(from: yourDate!)
        
        self.ActualSelectedTime = self.selectedTime
        self.ActualSelectedReminderOption = self.selectedReminderOption
        self.ActualSelectedRepeatOption = self.selectedRepeatOption
        
        if(self.selectedTime.count > 0)
        {
            myStringafd.append(" \(self.selectedTime)")
        }
        
        // var isDateAdded = false
        for tg in self.tagsView.tagViews
        {
            if(tg.image(for: .normal) == UIImage(named: "icon_schedule_padding"))
            {
              // tg.setTitle("\(myStringafd)", for: .normal)
                  self.tagsView.removeTagView(tg)
              // isDateAdded = true
               break;
            }
        }
        
        //if(!isDateAdded)
        //{
            self.tagsView.addTag("\(myStringafd)", image: UIImage(named: "icon_schedule_padding")).onTap = { tagView in
                print("tagview text is \(tagView.title(for: .normal)!)")
                self.selectedDate = Date()
                self.ActualSelectedDate = Date()
                self.selectedTime = ""
                self.ActualSelectedTime = ""
                self.isTimeSelected = false
                self.tagsView.removeTagView(tagView)
                self.setTagContainerFrame()
                self.selectedReminderOption = ""
                self.selectedRepeatOption = ""
                self.ActualSelectedReminderOption = AppDelegate.sharedDelegate().DefaultReminderOption
                self.ActualSelectedRepeatOption = ""
                self.CustomSelectedText = ""
            }
       // }
        
        self.setTagContainerFrame()
        
    }
    @IBAction func btnCancelScheduleClicked(_ sender: Any)
    {
        self.cancelSchedule()
    }
    
    func cancelSchedule()
    {
        self.vw_containerAddTask.isHidden = false
        self.txtTaskName.becomeFirstResponder()
        self.vw_CalendarContainer.removeFromSuperview()
        if(self.ActualSelectedTime.count == 0)
        {
            self.isTimeSelected = false
        }
        self.calendar.deselect(self.selectedDate)
        self.selectedRepeatOption = AppDelegate.sharedDelegate().arRepeatOptions[0]
        self.selectedReminderOption = AppDelegate.sharedDelegate().arReminderOptions[0]
        self.CustomSelectedText = ""
    }
    
    @IBAction func btnScheduleTimerClicked(_ sender: Any)
    {
        //self.ActualSelectedTime.count > 0 ||
        if(self.isTimeSelected)
        {
            self.vw_schTimeWithRemove.isHidden = false
        }
        else
        {
            self.vw_schTimeWithRemove.isHidden = true
        }
        self.AddSchOptionsView(viewTobeAdded: self.vw_ScheduleTimeContainer)
    }
    
    @IBAction func btnScheduleRemndClicked(_ sender: Any)
    {
        self.cns_schedule_custom_height.constant = 0
        self.ScheduleReptRemndSelection = "Reminder"
        self.AddSchOptionsView(viewTobeAdded: self.vw_ScheduleReptRemndContainer)
        if(self.selectedReminderOption.count > 0)
        {
            self.pck_ScheduleReptRemnd.reloadComponent(0)
            self.pck_ScheduleReptRemnd.selectRow(AppDelegate.sharedDelegate().arReminderOptions.firstIndex(of: self.selectedReminderOption)!, inComponent: 0, animated: false)
        }
        else
        {
            self.pck_ScheduleReptRemnd.selectRow(0, inComponent: 0, animated: false)
        }
    }
    
    @IBAction func btnScheduleReptClicked(_ sender: Any)
    {
        self.cns_schedule_custom_height.constant = self.cns_SchTimeCancelButton_height.constant - 1
        self.ScheduleReptRemndSelection = "Repeat"
        self.AddSchOptionsView(viewTobeAdded: self.vw_ScheduleReptRemndContainer)
        if(self.selectedRepeatOption.count > 0)
        {
            self.pck_ScheduleReptRemnd.reloadComponent(0)
            
            if(AppDelegate.sharedDelegate().arRepeatOptions.contains(self.selectedRepeatOption))
            {
                self.pck_ScheduleReptRemnd.selectRow(AppDelegate.sharedDelegate().arRepeatOptions.firstIndex(of: self.selectedRepeatOption)!, inComponent: 0, animated: false)
            }
            else
            {
                self.pck_ScheduleReptRemnd.selectRow(0, inComponent: 0, animated: false)
            }
        }
        else
        {
             self.pck_ScheduleReptRemnd.selectRow(0, inComponent: 0, animated: false)
        }
    }
    
    @objc func RepeatCustomSelected(notification : NSNotification)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleReptRemndContainer.removeFromSuperview()
        self.CustomSelectedText = "Every \(notification.userInfo!["Custom"] as! String)"
        self.selectedRepeatOption = self.CustomSelectedText
    }
    
    @IBAction func btnRepeatCustomClicked(_ sender: Any)
    {
        let RepeatCustomVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "RepeatCustomVC") as! RepeatCustomVC
        RepeatCustomVC.selectedCustomText = self.CustomSelectedText
        self.navigationController?.pushViewController(RepeatCustomVC, animated: false)
    }
    
    func AddSchOptionsView(viewTobeAdded : UIView)
    {
        self.vw_clearScheduleBG.isHidden = false
        self.vw_CalendarContainer.isUserInteractionEnabled = false
        let wd = UIScreen.main.bounds.size.width
        let stY = self.vw_CalendarContainer.frame.origin.y +  ((self.vw_CalendarContainer.frame.size.height - viewTobeAdded.frame.size.height)/2)
        viewTobeAdded.frame = CGRect(x: (wd - pickerWidth)/2, y: stY, width: pickerWidth, height: viewTobeAdded.frame.size.height)
        self.parent!.view.addSubview(viewTobeAdded)
    }
    
    @IBAction func btnCancelSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleReptRemndContainer.removeFromSuperview()
    }
    @IBAction func btnAddSchReptRemndClicked(_ sender: Any)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleReptRemndContainer.removeFromSuperview()
        if(self.ScheduleReptRemndSelection == "Reminder")
        {
            self.selectedReminderOption = AppDelegate.sharedDelegate().arReminderOptions[self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)]
        }
        else
        {
            self.selectedRepeatOption = AppDelegate.sharedDelegate().arRepeatOptions[self.pck_ScheduleReptRemnd.selectedRow(inComponent: 0)]
            self.CustomSelectedText = ""
        }
    }
    
    @IBAction func btnCancelSchTimeClicked(_ sender: Any)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleTimeContainer.removeFromSuperview()
    }
    
    @IBAction func btnRemoveSchTimeClicked(_ sender: Any)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleTimeContainer.removeFromSuperview()
        
        self.isTimeSelected = false
        self.selectedTime = ""
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        let cTime = dateFormatter.string(from: Date())
        let date = dateFormatter.date(from: cTime)
        self.dtPicker.date = date!
    }
    
    @IBAction func btnAddSchTimeClicked(_ sender: Any)
    {
        self.vw_clearScheduleBG.isHidden = true
        self.vw_CalendarContainer.isUserInteractionEnabled = true
        self.vw_ScheduleTimeContainer.removeFromSuperview()
        
        self.isTimeSelected = true
        
          let formatter = DateFormatter()
          formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

          let myString = formatter.string(from: self.dtPicker.date)
          let yourDate = formatter.date(from: myString)
          //then again set the date format whhich type of output you need
          formatter.dateFormat = "hh:mm a"
          // again convert your date to string
          self.selectedTime = formatter.string(from: yourDate!)
          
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
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any])
        {
            
             var currentCount = 0
             var currentTag  : TagView? = nil
             for tg in self.tagsView.tagViews
             {
                 if(tg.image(for: .normal) == UIImage(named: "icon_attachment_padding"))
                 {
                    //tg.setTitle("\(Int(tg.title(for: .normal)!)! + 1)", for: .normal)
                    currentTag = tg
                    currentCount = Int(tg.title(for: .normal)!)!
                    break;
                 }
             }
            
            self.dismiss(animated: true, completion: nil)
            
            let mediaType = info[UIImagePickerController.InfoKey.mediaType] as AnyObject
            
            if mediaType as! String == kUTTypeImage as String
            {
                if (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) != nil
                {
                  
                     let capturedImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
                     //.fixOrientation()!.resized(withPercentage: 50)!
                   self.arAttachmentMappingContainer.append(("CapturedImages","\(self.CapturedImages.count)"))
                  self.CapturedImages.append(capturedImage.scaleAndRotateImages()!.jpegData(compressionQuality:
                     1)!)
                                    
                     self.TotalAddedSize = self.TotalAddedSize + Double((self.CapturedImages.last!.count/1000000))
                     print("image selected 1")
                 
                     if(currentCount > 0)
                     {
                           currentTag!.setTitle("\(currentCount + 1)", for: .normal)
                     }
                     else
                     {
                           currentTag = self.addAttachmentTag()
                     }
                   
                     self.setTagContainerFrame()
                }
            }
            else if mediaType as! String == kUTTypeMovie as String
            {
                let videoURL = info[UIImagePickerController.InfoKey.mediaURL] as? URL
                print("VIDEO URL: \(videoURL!)")
             
                let uploadURL = URL.init(fileURLWithPath: "\(NSTemporaryDirectory())\(NSUUID().uuidString).mov")
              
                 self.compressVideo(videoURL, outputURL: uploadURL, handler: {completion  in

                         if completion?.status == .completed {
                             //  selected_Video_compress_Data = Data(contentsOf: uploadURL)
                             do {

                                 let asset = AVAsset(url: videoURL!)
                                 let imageGenerator = AVAssetImageGenerator(asset: asset)
                                 imageGenerator.appliesPreferredTrackTransform = true
                                 let time = CMTimeMake(value: 0, timescale: 1)
                                 let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                             self.arAttachmentMappingContainer.append(("CapturedVideos","\(self.CapturedVidThumbs.count)"))
                                 self.CapturedVidThumbs.append(UIImage(cgImage:imageRef).scaleAndRotateImages()!)
                                 self.CapturedVideos.append(uploadURL)
                                 
                                 let dt = try Data(contentsOf: uploadURL)
                                 self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                                 print("File size after compression: \(Double(dt.count / 1048576)) mb")
                             
                                 DispatchQueue.main.async {
                                         if(currentCount > 0)
                                         {
                                               currentTag!.setTitle("\(currentCount + 1)", for: .normal)
                                         }
                                         else
                                         {
                                               currentTag = self.addAttachmentTag()
                                         }
                                         self.setTagContainerFrame()
                                 }
                                 
                               }catch{
                                 
                             }
                         
                         } else {}

                 })
            }
            self.txtTaskName.becomeFirstResponder()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            self.dismiss(animated: true, completion: nil)
            self.txtTaskName.becomeFirstResponder()
        }
        
        func addAttachmentTag() -> TagView
        {
            let newTg = self.tagsView.addTag("1", image: UIImage(named: "icon_attachment_padding"))
                newTg.onTap = { tagView in
                 print("tagview text is \(tagView.title(for: .normal)!)")
                 self.tagsView.removeTagView(tagView)
                 self.removeAllAttachment()
                 self.setTagContainerFrame()
             }
            return newTg
        }
        
        func removeAllAttachment()
        {
            self.SelectedDocuments.removeAll()
            self.CapturedImages.removeAll()
            self.CapturedVideos.removeAll()
            self.CapturedVidThumbs.removeAll()
            self.SelectedImages.removeAll()
            self.SelectedVideos.removeAll()
            self.SelectedVidThumbs.removeAll()
            self.SelectedOriginalVideos.removeAll()
            self.arAttachmentMappingContainer.removeAll()
            self.SelectedImageNames.removeAll()
            self.SelectedVideoNames.removeAll()
        }
        
        func dismissPhotoPicker(withPHAssets: [PHAsset])
        {
            // if you want to used phasset.
            self.selectedAssets = withPHAssets
            self.txtTaskName.becomeFirstResponder()
            
            var currentCount = 0
            var currentTag  : TagView? = nil
            for tg in self.tagsView.tagViews
            {
                if(tg.image(for: .normal) == UIImage(named: "icon_attachment_padding"))
                {
                   //tg.setTitle("\(Int(tg.title(for: .normal)!)! + 1)", for: .normal)
                   currentTag = tg
                   currentCount = Int(tg.title(for: .normal)!)!
                   break;
                }
            }
                
            let manager = PHImageManager.default()
            let options = PHImageRequestOptions()
            options.version = .original
            options.isSynchronous = true
            
            for ast in withPHAssets
            {
                if(ast.mediaType == .image)
                {
                       manager.requestImageData(for: ast, options: options) { data, _, _, _ in
                        self.arAttachmentMappingContainer.append(("SelectedImages","\(self.SelectedImages.count)"))
                            let fname = ast.value(forKey: "filename") as! String
                            self.SelectedImageNames.append(fname)
                            self.SelectedImages.append(UIImage(data: data!)!.resized(withMaxVal: 640)!.jpegData(compressionQuality:
                                               1)!)
                            self.TotalAddedSize = self.TotalAddedSize + Double((data!.count/1000000))
                            
                            if(currentCount > 0)
                            {
                                 currentTag!.setTitle("\(currentCount + 1)", for: .normal)
                            }
                            else
                            {
                                 currentTag = self.addAttachmentTag()
                            }
                            currentCount = currentCount + 1
                            self.setTagContainerFrame()
                       }
                }
                else if(ast.mediaType == .video)
                {
                    let options: PHVideoRequestOptions = PHVideoRequestOptions()
                    options.version = .original
                    let fname = ast.value(forKey: "filename") as! String
                    
                    PHImageManager.default().requestAVAsset(forVideo: ast, options: options, resultHandler: {(asset: AVAsset?, audioMix: AVAudioMix?, info: [AnyHashable : Any]?) -> Void in
                       if let urlAsset = asset as? AVURLAsset
                       {
                            let localVideoUrl: URL = urlAsset.url as URL
                        
                                let uploadURL = URL.init(fileURLWithPath: "\(NSTemporaryDirectory())\(NSUUID().uuidString).mov")
                        
                                self.compressVideo(localVideoUrl, outputURL: uploadURL, handler: {completion  in

                                    if completion?.status == .completed {
                                       
                                        do {
                                             
                                            let asset = AVAsset(url: localVideoUrl)
                                            let imageGenerator = AVAssetImageGenerator(asset: asset)
                                            imageGenerator.appliesPreferredTrackTransform = true
                                            let time = CMTimeMake(value: 0, timescale: 1)
                                            let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                                        self.arAttachmentMappingContainer.append(("SelectedVideos","\(self.SelectedVidThumbs.count)"))
                                            self.SelectedVidThumbs.append(UIImage(cgImage:imageRef))
                                            self.SelectedVideos.append(uploadURL)
                                            self.SelectedVideoNames.append(fname)
                                            self.SelectedOriginalVideos.append(localVideoUrl)
                                        
                                            let dt = try Data(contentsOf: uploadURL)
                                            self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                                            print("File size AFTER compression: \(Double(dt.count / 1048576)) mb")
                                           
                                            DispatchQueue.main.async
                                            {
                                               if(currentCount > 0)
                                               {
                                                     currentTag!.setTitle("\(currentCount + 1)", for: .normal)
                                               }
                                               else
                                               {
                                                     currentTag = self.addAttachmentTag()
                                               }
                                               currentCount = currentCount + 1
                                               self.setTagContainerFrame()
                                            }
                                    }catch{}
                                } else {}
                             })
                          // }
                        } else {}
                   })
                }
            }
         
        }

        func photoPickerDidCancel() {
            // cancel
        }

        func dismissComplete() {
            // picker dismiss completion
        }
        
        public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            
            guard let myURL = urls.first else {
                return
            }
            print("import result : \(myURL)")
            self.txtTaskName.becomeFirstResponder()
            dismiss(animated: true, completion: {  })
            
            var isFirstDoc = true
            for tg in self.tagsView.tagViews
            {
                if(tg.image(for: .normal) == UIImage(named: "icon_attachment_padding"))
                {
                    let cnt = Int(tg.title(for: .normal)!)!
                    if(urls.count > 7 - cnt)
                    {
                          self.showMessageAlert(message: self.MessageMaximumAttachments)
                          return
                    }
                    else
                    {
                         tg.setTitle("\(cnt + urls.count)", for: .normal)
                    }
                  
                   isFirstDoc = false
                   break;
                }
            }
            
            if(isFirstDoc)
            {
                if(urls.count > 7)
                {
                    self.showMessageAlert(message: self.MessageMaximumAttachments)
                    return
                }
                
                self.tagsView.addTag("\(urls.count)", image: UIImage(named: "icon_attachment_padding")).onTap = { tagView in
                    print("tagview text is \(tagView.title(for: .normal)!)")
                    self.tagsView.removeTagView(tagView)
                    self.removeAllAttachment()
                    self.setTagContainerFrame()
                }
            }
            
            for kIdx in 0..<urls.count
            {
                do {
                        let dt = try Data(contentsOf: urls[kIdx])
                        self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                }
                catch{}
                self.arAttachmentMappingContainer.append(("Document","\(self.SelectedDocuments.count + kIdx)"))
            }
            self.SelectedDocuments.append(contentsOf: urls)
            self.setTagContainerFrame()
           
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            print("view was cancelled")
            self.txtTaskName.becomeFirstResponder()
            dismiss(animated: true, completion: nil)
        }

        func minimumDate(for calendar: FSCalendar) -> Date {
            return Date()
        }
        
        func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
            self.selectedDate = date
        }
        
        func CallAddTaskService()
        {
            var OnlyDate = ""
            var OnlyTime = ""
            
            for tg in self.tagsView.tagViews
            {
                if(tg.image(for: .normal) == UIImage(named: "icon_schedule_padding"))
                {
                    OnlyDate = String(tg.title(for: .normal)!.prefix(11))
                    if(tg.title(for: .normal)!.count > 11)
                    {
                     
                        let formatter = DateFormatter()
                        formatter.dateFormat = "dd MMM YYYY hh:mm a"
                                                  
                        let yourDate = formatter.date(from: tg.title(for: .normal)!)
                        formatter.dateFormat = "HH:mm"
                        OnlyTime = formatter.string(from: yourDate!)
                    }
                    break;
                }
            }
            
            var params : [String : Any] = [AddProjectKeys.keyProjectName : self.txtTaskName.text!, AddProjectKeys.keyServiceType : "task", AddProjectKeys.keyProjectFlag : "\(self.selectedFlag)", AddProjectKeys.keyProjectParentId : "\(self.selectedProjectId)", AddProjectKeys.keyProjectDueDate : OnlyDate, AddProjectKeys.keyProjectDueDateTime : OnlyTime, AddProjectKeys.keyProjectReminder :self.ActualSelectedReminderOption, AddProjectKeys.keyProjectRepeat : self.ActualSelectedRepeatOption, AddProjectKeys.keyProjectTagNames : self.selectedTags.joined(separator: ","), AddProjectKeys.keyProjectContactEmailIds : self.SelectedMemberEmails.joined(separator: ",")]
            
            if(self.arComments.count > 0)
            {
                params[AddProjectKeys.keyProjectComments] =  JSON(self.arComments).rawString(String.Encoding.utf8)
            }
                          
              var imgParams : [String : Any] = [:]
              var videoParams : [String : Any] = [:]
              var documentParams : [String : Any] = [:]

              for kIndx in 0..<self.CapturedImages.count
              {
                 if(kIndx == 0)
                 {
                    imgParams["Img_\(UUID().uuidString)iT@sk$Image.jpg"] = self.CapturedImages[kIndx]
                 }
                 else
                 {
                    imgParams["Img_\(UUID().uuidString)iT@sk$Image\(kIndx).jpg"] = self.CapturedImages[kIndx]
                 }
              }
              for kIndx in 0..<self.SelectedImages.count
              {
                  imgParams["Img_\(UUID().uuidString)iT@sk$\(self.SelectedImageNames[kIndx])"] = self.SelectedImages[kIndx]
              }
              
              for kIndx in 0..<self.CapturedVideos.count
              {
                if(kIndx == 0)
                {
                    videoParams["Vid_\(UUID().uuidString)iT@sk$Video.mov"] = self.CapturedVideos[kIndx]
                }
                else
                {
                    videoParams["Vid_\(UUID().uuidString)iT@sk$Video\(kIndx).mov"] = self.CapturedVideos[kIndx]
                }
              }
              for kIndx in 0..<self.SelectedVideos.count
              {
                  videoParams["Vid_\(UUID().uuidString)iT@sk$\(self.SelectedVideoNames[kIndx])"] = self.SelectedVideos[kIndx]
              }
              
              for kIndx in 0..<self.SelectedDocuments.count
              {
                  documentParams["Doc_\(UUID().uuidString)"] = self.SelectedDocuments[kIndx]
              }
        
            NetworkUtilities.shared.makePOSTwithMultipartFormDataRequest(with: API.baseURL + API.add_project_task_api, fromWhere: "", parameters: params, imageParameters: imgParams, VideoParameters : videoParams, DocumentParameters: documentParams, ImgData: nil, VideoData: nil) { (response) in

                self.delegate?.ShowHideActivityIndicator(type: "hide")
                self.delegate?.setInteractionAndBg(val : true, ApplyOnBaseView: true)
                
                self.btnAddTask.isHidden = false
                self.vw_containerAddTask.removeFromSuperview()
                self.vw_AddTaskDataSelection.layer.mask = nil
                self.vw_AddTaskDataSelection.removeFromSuperview()
                
                self.txtTaskName.text = ""
                self.tagsView.removeAllTags()
                self.setTagContainerFrame()
                let currId = self.selectedProjectId
                self.selectedProjectId = 0

                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                        self.parent!.view.makeToast("Task Added Successfully.")
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddTaskDone), object: nil, userInfo: ["PrjId" : currId])
                        
                        self.delegate?.NewTaskAddedSuccessfully(PrjId: currId)
                    }
                    else
                    {
                        self.parent!.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                       // self.lblErrorMessage.text = response.result[MainResponseCodeConstant.keyResponseText].stringValue
                    }
                }
                else
                {
                    self.parent!.showMessageAlert(message: response.error!.localizedDescription)
                   // self.lblErrorMessage.text = response.error!.localizedDescription
                }
                
                
                self.selectedFlag = 1
                self.selectedTags.removeAll()
                self.SelectedMembers.removeAll()
                self.SelectedMemberEmails.removeAll()
                self.arComments.removeAll()
                self.selectedDate = Date()
                self.ActualSelectedDate = Date()
                self.ScheduleReptRemndSelection = ""
                self.selectedTime = ""
                self.isTimeSelected = false
                self.ActualSelectedTime = ""
                self.selectedAssets.removeAll()
                self.selectedReminderOption = ""
                self.selectedRepeatOption = ""
                self.ActualSelectedReminderOption = AppDelegate.sharedDelegate().DefaultReminderOption
                self.ActualSelectedRepeatOption = ""
                self.CustomSelectedText = ""
                self.removeAllAttachment()
            }
        }
        
        func CallListProjectMembersService()
        {
           // self.view.isUserInteractionEnabled = false
             delegate?.ShowHideActivityIndicator(type: "show")
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_project_members_api, parameters: [GetMembersListParam.keyProjectTaskId : self.selectedProjectId]) { (response) in
               
              //  self.view.isUserInteractionEnabled = true
                self.delegate?.ShowHideActivityIndicator(type: "hide")
           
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
        
        func compressVideo(_ inputURL: URL?, outputURL: URL?, handler completion: @escaping (AVAssetExportSession?) -> Void) {
               var urlAsset: AVURLAsset? = nil
               if let inputURL = inputURL {
                   urlAsset = AVURLAsset(url: inputURL, options: nil)
               }
               var exportSession: AVAssetExportSession? = nil
               if let urlAsset = urlAsset {
                   exportSession = AVAssetExportSession(asset: urlAsset, presetName: AVAssetExportPresetMediumQuality)
               }
               exportSession?.outputURL = outputURL
               exportSession?.outputFileType = .mov
               exportSession?.shouldOptimizeForNetworkUse = true
               exportSession?.exportAsynchronously(completionHandler: {
                   print("compress compress sucessfully")
                   completion(exportSession)
                   print("compress sucessfully")
                   if let outputURL = outputURL {
                       print("compress outputURL \(outputURL)")
                   }

                   if exportSession?.status == .completed {
                       print("expoet completed")
                   }

               })
           }

}
