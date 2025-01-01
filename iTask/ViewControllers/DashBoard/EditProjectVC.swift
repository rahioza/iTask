//
//  EditProjectVC.swift
//  iTask
//
//  Created by Intelli on 2020-02-05.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import MobileCoreServices
import IGColorPicker
import Photos
import AVKit

class EditProjectVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, UIPickerViewDelegate, UIPickerViewDataSource, UINavigationControllerDelegate, ColorPickerViewDelegate, ColorPickerViewDelegateFlowLayout {

    @IBOutlet weak var txtNotes: UITextView!
    @IBOutlet weak var txtProjectName: UITextField!
    @IBOutlet var vw_state_contanier: UIView!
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
    @IBOutlet weak var colorPickerView: ColorPickerView!
    @IBOutlet weak var selectedColorView: UIButton!
    @IBOutlet weak var vw_ColorSelection: UIView!
    @IBOutlet weak var vw_DateSelWithRemove: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet var cns_lblToolTipHeight: NSLayoutConstraint!
    @IBOutlet var cns_lblToolTipWidth: NSLayoutConstraint!
    @IBOutlet weak var lblToolTip: UILabel!
    @IBOutlet weak var vw_InnerScroll: UIView!
    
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
    var SelectedStatus = 1
    var ParentProjectId = 0
    var OnlyDate = ""
    var OnlyTime = ""
    var CustomSelectedText = ""
    var level = 0
    var isCreator = 0
    var OldProjectStatus = 1
    var arInteractedContacts : [clsInteractedMembers] = []
    var changeChildStatus = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        self.CallListProjectsService()
        self.CallViewProjectService()
       // self.dtPicker.minimumDate = Date()
        
        //self.vw_prjSelection.layer.cornerRadius = 20
        self.vw_state_contanier.layer.cornerRadius = 5
        self.vw_state_contanier.layer.borderWidth = 1
        self.vw_state_contanier.layer.borderColor = UIColor.gray.cgColor
        self.vw_flags_contanier.layer.cornerRadius = 5
        self.vw_flags_contanier.layer.borderWidth = 1
        self.vw_flags_contanier.layer.borderColor = UIColor.gray.cgColor
    
        colorPickerView.delegate = self
        colorPickerView.layoutDelegate = self
        colorPickerView.style = .circle
        colorPickerView.selectionStyle = .check
        colorPickerView.isSelectedColorTappable = false
        //colorPickerView.preselectedIndex = colorPickerView.colors.indices.first
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_SchRptRmndCancelButton_height.constant  = 40
            self.cns_SchTimeCancelButton_height.constant  = 40
            self.cns_vwPrjCancelButton_height.constant  = 40
            self.cns_vwClorCancelButton_height.constant = 40
            self.cns_SchTimeCancelButtonWithRemove_height.constant = 40
            self.cns_lblToolTipWidth.constant = 140
            self.cns_lblToolTipHeight.constant = 38
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(RepeatCustomSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRepeatCustomSelection), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(TagSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectTagSelectionDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ContactSelected), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectCntSelectionDone), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
        
        self.txtProjectName.attributedPlaceholder = NSAttributedString(string: "e.g. I-task",
                                                                       attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.addPrjLightGrayColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23) : UIFont(name: "Helvetica", size: 18))!])
        
        self.txtNotes.text = "Note"
        self.txtNotes.textColor = UIColor.ColorCodes.addPrjLightGrayColor
      //  self.txtNotes.font = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22) : UIFont(name: "Helvetica", size: 17)
        
        self.tblProjectList.register(UINib(nibName: "AddTaskProjectsListingTblCell", bundle: nil), forCellReuseIdentifier: "AddTaskProjectsListingTblCell")
        
        // Do any additional setup after loading the view.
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
            if(ChildAr!.contains(self.ProjectTaskId))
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
    }
    
    func AddChildren(forProject prj: clsProject) {
        self.arProjectsWithChildren.append(prj)
        for subprj in prj.ChildProjects {
            if !subprj.ChildProjects.isEmpty  {
                if(subprj.ProjectId == self.ProjectTaskId)
                {}
                else
                {
                    AddChildren(forProject: subprj)
                }
            }
            else
            {
                if(subprj.ProjectId == self.ProjectTaskId)
                {}
                else
                {
                    self.arProjectsWithChildren.append(subprj)
                }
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
   

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
             self.txtNotes.text = "Note"
             self.txtNotes.textColor = UIColor.ColorCodes.addPrjLightGrayColor
             //self.txtNotes.font = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 24) : UIFont(name: "Helvetica-Bold", size: 19)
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
            self.CallEditProjectService()
        }
    }
    
    func CallEditProjectService()
    {
        self.view.endEditing(true)
        var lvl =  1
        if(self.arProjectsWithChildren.contains(where: { $0.ProjectId == self.ParentProjectId }))
        {
            let idx  = self.arProjectsWithChildren.firstIndex(where: { $0.ProjectId == self.ParentProjectId }) ?? 0
            lvl = self.arProjectsWithChildren[idx].ActualProjectLevel! + 1
        }
        
        if(self.OldProjectStatus == 3 || self.OldProjectStatus == 4)
        {
            lvl = self.objTaskDetails!.Level
        }
        
        var params : [String : Any] = [AddProjectKeys.keyProjectId : self.ProjectTaskId , AddProjectKeys.keyProjectName : self.txtProjectName.text!, AddProjectKeys.keyProjectFlag : "\(self.SelectedFlag)", AddProjectKeys.keyProjectStatus : "\(self.SelectedStatus)", AddProjectKeys.keyProjectColor : self.selectedColorView.backgroundColor!.toHex() ?? "", AddProjectKeys.keyProjectParentId : "\(self.ParentProjectId)", AddProjectKeys.keyProjectLevel : "\(lvl)", AddProjectKeys.keyProjectDueDate : self.OnlyDate, AddProjectKeys.keyProjectDueDateTime : self.OnlyTime, AddProjectKeys.keyProjectReminder : self.lblReminder.title(for: .normal)!, AddProjectKeys.keyProjectRepeat : self.lblRepeat.title(for: .normal)!]
        
        if(self.lblTagsName.title(for: .normal) != "No Tag")
        {
            params[AddProjectKeys.keyProjectTagNames] = self.lblTagsName.title(for: .normal)!
        }
        if(self.lblContactNames.title(for: .normal) != "No Member")
        {
            params[AddProjectKeys.keyProjectContactEmailIds] = Array(Set(self.arOnlyEmailIds)).joined(separator: ",")
        }
        if self.txtNotes.textColor == UIColor.ColorCodes.themeBlkColor
        {
            params[AddProjectKeys.keyProjectNotes] = self.txtNotes.text!
        }
        
        params[AddProjectKeys.keyIsUpdateStatus] = self.changeChildStatus
        
        // ["testUpload1" : self.CapturedImages[0], "testUpload2" : self.CapturedImages[1]]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.update_project_api, parameters: params) { (response) in
        
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
           
            if(response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    var txtToShow = "Project Edited Successfully."
                    var isRepeatingProject = false
                    
                    if(self.SelectedStatus != self.OldProjectStatus)
                    {
                        //if(self.SelectedStatus == 4)
                        //{
                            var dict : [AnyHashable : Any] = [:]
                            dict[PushNotificationKeysConstant.keyId] = self.ProjectTaskId
                           
                            //lvl == 1 &&
                            if(self.OldProjectStatus == 3 || self.OldProjectStatus == 4)
                            {
                                dict["RefreshDashBoard"] = 1
                            }
                        
                            if(response.result[MainResponseCodeConstant.keyRepeatedProject].exists())
                            {
                                   isRepeatingProject = true
                                   dict[PushNotificationKeysConstant.keyStatus] = 1
                                   txtToShow = "Project Edited Successfully and new instance of the project is created as this is repeating project."
                            }
                            else
                            {
                                dict[PushNotificationKeysConstant.keyStatus] = self.SelectedStatus
                                if(self.SelectedStatus == 3 || self.SelectedStatus == 4) //lvl == 1 &&
                                {
                                    dict["RefreshDashBoard"] = 1
                                }
                            }
                        
                            if(response.result[PushNotificationKeysConstant.keyAllParentIds].exists())
                            {
                                dict[PushNotificationKeysConstant.keyAllParentIds] = response.result[PushNotificationKeysConstant.keyAllParentIds].stringValue
                            }
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict)
                        
                        
                            if(response.result[MainResponseCodeConstant.keyParentProjectStatus].intValue == 4)
                            {
                                   var dict2 : [AnyHashable : Any] = [:]
                                   dict2[PushNotificationKeysConstant.keyId] = self.ParentProjectId
                                   dict2[PushNotificationKeysConstant.keyStatus] = 4
                                   if(self.isCreator == 1)
                                   {
                                       dict2["RefreshDashBoard"] = 1
                                   }
                                   if(response.result[PushNotificationKeysConstant.keyAllParentIds].exists())
                                   {
                                       dict2[PushNotificationKeysConstant.keyAllParentIds] = response.result[PushNotificationKeysConstant.keyAllParentIds].stringValue
                                   }
                                   NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectStatusChanged), object: nil, userInfo: dict2)
                            }
                        //}
                    }
                    
                    AppDelegate.sharedDelegate().window?.makeToast(txtToShow)
                    
                    let arMembers : [String] = response.result[MainResponseCodeConstant.keyMembersList].arrayValue.map({ $0.stringValue })
                    
                    var dict : [AnyHashable : Any] = [:]
                    dict[PushNotificationKeysConstant.keyId] = self.ProjectTaskId
                    dict[PushNotificationKeysConstant.keyMembers] = arMembers.joined(separator: ",")
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectMembersEdited), object: nil, userInfo: dict)
                    
                    if(self.objTaskDetails?.ProjectTaskName != self.txtProjectName.text)
                    {
                        dict[PushNotificationKeysConstant.keyName] = self.txtProjectName.text
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectNameEdited), object: nil, userInfo: dict)
                    }
                    
                    
                    dict = [:]
                    dict[PushNotificationKeysConstant.keyParentId] = self.objTaskDetails?.ParentId
                                        
                     self.objTaskDetails?.ProjectTaskId = self.ProjectTaskId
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
                     self.objTaskDetails?.DueDate = response.result[TasksSubProjectsListKeys.DueDate].stringValue
                     self.objTaskDetails?.ParentId = self.ParentProjectId
                     dict[PushNotificationKeysConstant.keyTaskDetails] = self.objTaskDetails
                                                         
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectDetailsEdited), object: nil, userInfo: dict)
                    
                    if(dict[PushNotificationKeysConstant.keyParentId] as? Int != self.ParentProjectId)
                    {
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectParentEdited), object: nil, userInfo: nil)
                    }
                    
                    if(isRepeatingProject == true)
                    {
                        dict = [:]
                        dict[PushNotificationKeysConstant.keyId] = self.ProjectTaskId
                        if(response.result[PushNotificationKeysConstant.keyAllParentIds].exists())
                        {
                            dict[PushNotificationKeysConstant.keyAllParentIds] = response.result[PushNotificationKeysConstant.keyAllParentIds].stringValue
                        }
                        dict[PushNotificationKeysConstant.keyTaskDetails] = clsTasks_SubProjectsList(fromJson: response.result[MainResponseCodeConstant.keyRepeatedProject])
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateRepeatingProjectDetails), object: nil, userInfo: dict)
                    }
                    
                    if(response.result[MainResponseCodeConstant.keyTagsList].arrayValue.count > 0)
                    {
                        AppDelegate.sharedDelegate().arTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                        AppDelegate.sharedDelegate().arDashboardTags.insert(contentsOf: response.result[MainResponseCodeConstant.keyTagsList].arrayValue.reversed().compactMap(clsTags.init), at: 0)
                    }
                    
                    self.navigationController?.popViewController(animated: false)
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeFour)
                {
                   self.showMessageAlert(message: "Please Complete all tasks and Sub-Projects of this project first to mark it as in review or completed.")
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
        if(self.objTaskDetails?.Status == 3)
        {
            self.showMessageAlert(message: "This project is completed so change its status to active and save then only you can edit parent project.")
        }
        else if(self.objTaskDetails?.Status == 4)
        {
                self.showMessageAlert(message: "This project is under review so change its status to active and save then only you can edit parent project.")
        }
        else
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
    
    @IBAction func btnStateClicked(_ sender: Any)
    {
        let btnCurrent = sender as! UIButton
        
        if(self.objTaskDetails?.Status == 3 && self.level != 1 && (self.objTaskDetails?.ParentProjectStatus == 3 || self.objTaskDetails?.ParentProjectStatus == 4))
        {
            if(self.objTaskDetails?.ParentProjectStatus == 4)
            {
                self.showMessageAlert(message: "Parent Project is under review. Plese change its status to active then you can change this project's status.")
            }
            else
            {
                self.showMessageAlert(message: "Parent Project is completed. Plese change its status to active then you can change this project's status.")
            }
        }
        else
        {
            if((self.OldProjectStatus == 3 || self.OldProjectStatus == 4) && (btnCurrent.tag == 1 || btnCurrent.tag == 5))
            {
                    let alert = UIAlertController(title: "", message: "Do you want to change status of this project's tasks and subprojects to active?", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action) in
                        self.changeChildStatus = 1
                    }))
                    alert.addAction(UIAlertAction(title: "No", style: .default, handler: { (action) in
                        self.changeChildStatus = 0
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
//            else
//            {
                for btnState in self.vw_state_contanier.subviews
                {
                    btnState.backgroundColor = .clear
                }
                btnCurrent.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
                self.SelectedStatus = btnCurrent.tag
//            }
        }
        
        self.lblToolTip.isHidden = false
        switch btnCurrent.tag
        {
            case 1:
                self.lblToolTip.text = "Active"
            case 3:
                self.lblToolTip.text = "Completed"
            case 5:
                self.lblToolTip.text = "On Hold"
            case 4:
                self.lblToolTip.text = "In Review"
            default:
                self.lblToolTip.text = ""
        }
        self.vw_InnerScroll.bringSubviewToFront(self.lblToolTip)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.lblToolTip.isHidden = true
        }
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
       if(self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
       {
            self.showMessageAlert(message: "You are not allowed to edit members.")
       }
       else if(self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyEditMember]!.stringValue == PermissionTo.keyCreator)
       {
            self.showMessageAlert(message: "You are not allowed to edit members.")
       }
       else
       {
            let AddContactVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddContactVC") as! AddContactVC
            AddContactVC.arOnlyEmailIds = self.arOnlyEmailIds
            if(self.lblContactNames.title(for: .normal) != "No Member")
            {
                AddContactVC.arCurrentTags = self.lblContactNames.title(for: .normal)!.split(separator: ",").map(String.init)
            }
            AddContactVC.CalledFrom = "Edit"
            AddContactVC.arInteractedContacts = self.arInteractedContacts
            self.navigationController?.pushViewController(AddContactVC, animated: false)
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
    
    @IBAction func btnShowColorPickerClicked(_ sender: Any)
    {
        self.view.endEditing(true)
        let wd = UIScreen.main.bounds.size.width
        self.vw_ColorSelection.frame = CGRect(x: (wd - colorpickerWidth)/2, y: ((UIScreen.main.bounds.size.height - self.vw_prjSelection.frame.size.height)/2), width: colorpickerWidth, height: self.vw_ColorSelection.frame.size.height)
        self.view.addSubview(self.vw_ColorSelection)
        self.vw_header.isUserInteractionEnabled = false
        self.vw_clearBG.isHidden = false
    }
    
    // MARK: - ColorPickerViewDelegate
      
      func colorPickerView(_ colorPickerView: ColorPickerView, didSelectItemAt indexPath: IndexPath) {
          self.selectedColorView.backgroundColor = colorPickerView.colors[indexPath.item]
          self.vw_ColorSelection.removeFromSuperview()
          self.vw_header.isUserInteractionEnabled = true
          self.vw_clearBG.isHidden = true
      }
    
      @IBAction func btnCancelcolorSelectionClicked(_ sender: Any)
      {
           self.vw_clearBG.isHidden = true
           self.vw_header.isUserInteractionEnabled = true
           self.vw_ColorSelection.removeFromSuperview()
      }
       
      @IBAction func btnNoColorClicked(_ sender: Any)
      {
           self.vw_clearBG.isHidden = true
           self.vw_header.isUserInteractionEnabled = true
           self.vw_ColorSelection.removeFromSuperview()
           self.selectedColorView.backgroundColor = UIColor.clear
      }
      
      // MARK: - ColorPickerViewDelegateFlowLayout
      
      func colorPickerView(_ colorPickerView: ColorPickerView, sizeForItemAt indexPath: IndexPath) -> CGSize {
          return CGSize(width: 46, height: 46)
      }
      
      func colorPickerView(_ colorPickerView: ColorPickerView, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
          return 11
      }
      
      func colorPickerView(_ colorPickerView: ColorPickerView, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
          return 8
      }
      
      func colorPickerView(_ colorPickerView: ColorPickerView, insetForSectionAt section: Int) -> UIEdgeInsets {
          return UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15)
      }
    
    
    func CallListProjectsService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.list_projects_api, parameters: [ProjectListKey.keyType : "project"]) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            
            self.CallListInteactedMembersService()
            
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    let arProjects = response.result[MainResponseCodeConstant.keyProjectsList].arrayValue.compactMap(clsProject.init)
                    
                    for prj in arProjects
                    {
                        if(prj.ProjectId == self.ProjectTaskId)
                        {
                            
                        }
                        else
                        {
                            self.AddChildren(forProject: prj)
                        }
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
    
    func CallListInteactedMembersService()
    {
        self.view.isUserInteractionEnabled = false
        self.act_indicator.startAnimating()
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.interacted_members_list_api, parameters: nil) { (response) in
           
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
       
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    self.arInteractedContacts = response.result[MainResponseCodeConstant.keyMembersList].arrayValue.compactMap(clsInteractedMembers.init)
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
        if((self.objTaskDetails?.Note.count)! > 0)
        {
            self.txtNotes.text = self.objTaskDetails?.Note
        }
        
        let btnFlag  = self.vw_flags_contanier.viewWithTag((self.objTaskDetails?.Flag!)!)
        btnFlag!.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
        self.SelectedFlag = btnFlag!.tag
        
        let btnStatus = self.vw_state_contanier.viewWithTag((self.objTaskDetails?.Status!)!)
        btnStatus!.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
        self.SelectedStatus = btnStatus!.tag
        self.OldProjectStatus = self.SelectedStatus
        
        if((self.objTaskDetails?.ParentProjectName.count)! > 0)
        {
            self.ParentProjectId = (self.objTaskDetails?.ParentId!)!
            self.lblSelectedPrjName.setTitle(self.objTaskDetails?.ParentProjectName, for: .normal)
            self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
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
         
        var idx  = 0
        if((self.objTaskDetails?.Color.count)! > 0)
        {
            let clr = UIColor(hex: self.objTaskDetails!.Color)
            if(colorPickerView.colors.map({$0.toHex()}).contains(clr!.toHex()))
            {
                idx = colorPickerView.colors.map({$0.toHex()}).firstIndex(of: clr!.toHex())!
            }
            self.selectedColorView.backgroundColor = clr
        }
        self.colorPickerView.preselectedIndex = idx
        
        if((self.objTaskDetails?.DueDate.count)! > 0)
        {
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm"
            
            let date = formatter.date(from:"\((self.objTaskDetails?.DueDate)!) \((self.objTaskDetails?.DueDateTime)!)")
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
            var currentTags : [String] = []
            for email in self.arOnlyEmailIds
            {
                let ofArr = AppDelegate.sharedDelegate().EmailContacts.enumerated().filter({ String($0.element.emailAddresses.first?.value ?? "").lowercased() == email.lowercased() }).map({ $0.offset })
                if(ofArr.count > 0)
                {
                    currentTags.append(AppDelegate.sharedDelegate().EmailContacts[ofArr[0]].givenName)
                }
                else
                {
                    currentTags.append(String(email))
                }
            }
             
            self.lblContactNames.setTitle(currentTags.joined(separator: ","), for: .normal)
            self.lblContactNames.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        
    }
    
}
