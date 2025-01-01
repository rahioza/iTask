//
//  AddProjectVC.swift
//  iTask
//
//  Created by Intelli on 2019-10-14.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import IQKeyboardManagerSwift
import MobileCoreServices
import IGColorPicker
import TLPhotoPicker
import Photos
import AVKit
import QuickLook

class AddProjectVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, UIPickerViewDelegate, UIPickerViewDataSource, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate, ColorPickerViewDelegate, ColorPickerViewDelegateFlowLayout, TLPhotosPickerViewControllerDelegate,QLPreviewControllerDataSource {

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
    @IBOutlet weak var tblAttachmentList: UITableView!
    @IBOutlet var cns_tblAttachmentHeight: NSLayoutConstraint!
    @IBOutlet var cns_lblToolTipHeight: NSLayoutConstraint!
    @IBOutlet var cns_lblToolTipWidth: NSLayoutConstraint!
    @IBOutlet weak var lblToolTip: UILabel!
    @IBOutlet weak var vw_InnerScroll: UIView!
    
    var arProjectsWithChildren : [clsProject] = []
    let pickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 350 : 240)
    let dtpickerWidth : CGFloat = ((UIDevice.current.userInterfaceIdiom == .pad) ? 450 : 300)
    let colorpickerWidth : CGFloat = 300 //((UIDevice.current.userInterfaceIdiom == .pad) ? 300 : 300)
    var ScheduleReptRemndSelection = ""
    //var arRepeatOptions : [String] = []
    //var arReminderOptions : [String] = []
    var arOnlyEmailIds : [String] = []
    let imagePicker = UIImagePickerController()
    let customImagePicker = CustomPhotoPickerViewController()
    var SelectedFlag = 1
    var SelectedStatus = 1
    var ParentProjectId = 0
    var OnlyDate = ""
    var OnlyTime = ""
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
    var CustomSelectedText = ""
    lazy var previewItem = NSURL()
    var arInteractedContacts : [clsInteractedMembers] = []
    var isAddSubProject = false
    var ProjectIdForAddSubProject = 0
    var ProjectNameForAddSubProject = ""
    var SelectedImageNames : [String] = []
    var SelectedVideoNames : [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        self.CallListProjectsService()
        //self.dtPicker.minimumDate = Date()
        
        //self.vw_prjSelection.layer.cornerRadius = 20
        self.vw_state_contanier.layer.cornerRadius = 5
        self.vw_state_contanier.layer.borderWidth = 1
        self.vw_state_contanier.layer.borderColor = UIColor.gray.cgColor
        self.vw_flags_contanier.layer.cornerRadius = 5
        self.vw_flags_contanier.layer.borderWidth = 1
        self.vw_flags_contanier.layer.borderColor = UIColor.gray.cgColor
        self.imagePicker.delegate = self
        self.customImagePicker.delegate = self
        var configure = TLPhotosPickerConfigure()
        configure.numberOfColumn = 3
        configure.maxSelectedAssets = self.maximumAllowedAttachments
        customImagePicker.configure = configure
        
       // imagePicker.selectedAssets = self.selectedAssets
       // customImagePicker.logDelegate = self as? TLPhotosPickerLogDelegate
        
//        if(self.lblAttachmentCount.title(for: .normal) == nil)
//        {
//            self.lblAttachmentCount.isHidden = true
//        }
        
//        if(self.lblTagsName.title(for: .normal) == nil)
//        {
//            self.lblTagsName.isHidden = true
//        }
        
//        if(self.lblContactNames.title(for: .normal) == nil)
//        {
//           self.lblContactNames.isHidden = true
//        }
        
        colorPickerView.delegate = self
        colorPickerView.layoutDelegate = self
        colorPickerView.style = .circle
        colorPickerView.selectionStyle = .check
        colorPickerView.isSelectedColorTappable = false
        colorPickerView.preselectedIndex = colorPickerView.colors.indices.first
        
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
        
        self.txtProjectName.attributedPlaceholder = NSAttributedString(string: "e.g. I-task",
                                                                       attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.addPrjLightGrayColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 23) : UIFont(name: "Helvetica", size: 18))!])
        
        self.txtNotes.text = "Note"
        self.txtNotes.textColor = UIColor.ColorCodes.addPrjLightGrayColor
      //  self.txtNotes.font = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 22) : UIFont(name: "Helvetica", size: 17)
        
        self.tblProjectList.register(UINib(nibName: "AddTaskProjectsListingTblCell", bundle: nil), forCellReuseIdentifier: "AddTaskProjectsListingTblCell")
        self.tblAttachmentList.register(UINib(nibName: "DocAttachmentListTblCell", bundle: nil), forCellReuseIdentifier: "DocAttachmentListTblCell")
        self.tblAttachmentList.register(UINib(nibName: "MediaAttachmentListTblCell", bundle: nil), forCellReuseIdentifier: "MediaAttachmentListTblCell")
                  
        self.lblReminder.setTitle(AppDelegate.sharedDelegate().DefaultReminderOption, for: .normal)
        if(AppDelegate.sharedDelegate().DefaultReminderOption == AppDelegate.sharedDelegate().arReminderOptions[0])
        {
           self.lblReminder.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
        }
        else
        {
           self.lblReminder.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        
        // Do any additional setup after loading the view.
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
   

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
             self.txtNotes.text = "Note"
             self.txtNotes.textColor = UIColor.ColorCodes.addPrjLightGrayColor
             //self.txtNotes.font = (UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica-Bold", size: 24) : UIFont(name: "Helvetica-Bold", size: 19)
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(tableView == self.tblProjectList)
        {
            return self.arProjectsWithChildren.count
        }
        else
        {
            return self.arAttachmentMappingContainer.count
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        
        return (tableView == self.tblProjectList) ? 44.0 : ((self.arAttachmentMappingContainer[indexPath.row].0 == "Document") ? 55.0 : 150.0)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if(tableView == self.tblProjectList)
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
        else
        {
            if(self.arAttachmentMappingContainer[indexPath.row].0 == "Document")
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "DocAttachmentListTblCell", for: indexPath) as! DocAttachmentListTblCell
                cell.selectionStyle = .none
              
                cell.btn_remove.tag = indexPath.row
                cell.btn_remove.addTarget(self, action: #selector(btnRemoveAttachmentClicked(_:)), for: .touchUpInside)
                let idx = self.arAttachmentMappingContainer[indexPath.row].1
                cell.lblTitle.text = self.SelectedDocuments[Int(idx)!].lastPathComponent
                return cell
            }
            else
            {
                let cell = tableView.dequeueReusableCell(withIdentifier: "MediaAttachmentListTblCell", for: indexPath) as! MediaAttachmentListTblCell
                cell.selectionStyle = .none
            
                cell.btn_remove.tag = indexPath.row
                cell.btn_remove.addTarget(self, action: #selector(btnRemoveAttachmentClicked(_:)), for: .touchUpInside)
                let idx = self.arAttachmentMappingContainer[indexPath.row].1
                
                if(self.arAttachmentMappingContainer[indexPath.row].0 == "CapturedImages")
                {
                    cell.imgMedia.image = UIImage(data: self.CapturedImages[Int(idx)!])
                    cell.imgVideoIcon.isHidden = true
                }
                else if(self.arAttachmentMappingContainer[indexPath.row].0 == "CapturedVideos")
                {
                    cell.imgMedia.image = self.CapturedVidThumbs[Int(idx)!]
                    cell.imgVideoIcon.isHidden = false
                }
                else if(self.arAttachmentMappingContainer[indexPath.row].0 == "SelectedImages")
                {
                    cell.imgMedia.image = UIImage(data: self.SelectedImages[Int(idx)!])
                    cell.imgVideoIcon.isHidden = true
                }
                else if(self.arAttachmentMappingContainer[indexPath.row].0 == "SelectedVideos")
                {
                    cell.imgMedia.image = self.SelectedVidThumbs[Int(idx)!]
                    cell.imgVideoIcon.isHidden = false
                }
                return cell
                
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        if(tableView == self.tblProjectList)
        {
            self.vw_prjSelection.removeFromSuperview()
            self.vw_header.isUserInteractionEnabled = true
            self.vw_clearBG.isHidden = true
            self.ParentProjectId = self.arProjectsWithChildren[indexPath.row].ProjectId
        
            self.lblSelectedPrjName.setTitle(self.arProjectsWithChildren[indexPath.row].ProjectName, for: .normal)
            self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
        }
        else
        {
               let idx = self.arAttachmentMappingContainer[indexPath.row].1
               if(self.arAttachmentMappingContainer[indexPath.row].0 == "CapturedImages")
               {
                    let FullImgVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "FullmageVC") as! FullmageVC
                    FullImgVC.imgToLoad =  UIImage(data: self.CapturedImages[Int(idx)!])
                    self.navigationController?.pushViewController(FullImgVC, animated: false)
               }
               else if(self.arAttachmentMappingContainer[indexPath.row].0 == "CapturedVideos")
               {
                let player = AVPlayer(url: self.CapturedVideos[Int(idx)!])
                    let playerViewController = AVPlayerViewController()
                    playerViewController.player = player
                    self.present(playerViewController, animated: true) {
                        playerViewController.player!.play()
                    }
               }
               else if(self.arAttachmentMappingContainer[indexPath.row].0 == "SelectedImages")
               {
                    let FullImgVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "FullmageVC") as! FullmageVC
                    FullImgVC.imgToLoad =  UIImage(data: self.SelectedImages[Int(idx)!])
                    self.navigationController?.pushViewController(FullImgVC, animated: false)
               }
               else if(self.arAttachmentMappingContainer[indexPath.row].0 == "SelectedVideos")
               {
                    let player = AVPlayer(url: self.SelectedVideos[Int(idx)!])
                    let playerViewController = AVPlayerViewController()
                    playerViewController.player = player
                    self.present(playerViewController, animated: true) {
                        playerViewController.player!.play()
                    }
               }
               else if(self.arAttachmentMappingContainer[indexPath.row].0 == "Document")
               {
                    let itemUrl = self.SelectedDocuments[Int(idx)!]
                    if(itemUrl.pathExtension == "doc" || itemUrl.pathExtension == "xls" || itemUrl.pathExtension == "ppt" || itemUrl.pathExtension == "pdf" || itemUrl.pathExtension == "docx" || itemUrl.pathExtension == "xlsx" || itemUrl.pathExtension == "pptx" || itemUrl.pathExtension == "csv" || itemUrl.pathExtension == "txt" || itemUrl.pathExtension == "rtf" || itemUrl.pathExtension == "pages" || itemUrl.pathExtension == "key")
                    {
                               self.act_indicator.startAnimating()
                               self.view.isUserInteractionEnabled = false
                               // Set the preview item to display======
                               self.previewItem = itemUrl as NSURL
                               // Display file
                               let previewController = QLPreviewController()
                               previewController.dataSource = self
                               self.present(previewController, animated: true, completion: nil)
                               self.act_indicator.stopAnimating()
                               self.view.isUserInteractionEnabled = true
                    }
               }
        }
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
        else if(self.TotalAddedSize > self.MaxTotalUploadFilesSizeInMB)
        {
            self.showMessageAlert(message: self.MessageMaximumFileSize)
        }
        else
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallAddProjectService()
        }
    }
    
    func CallAddProjectService()
    {
        self.view.endEditing(true)
        var lvl =  1
        if(self.arProjectsWithChildren.contains(where: { $0.ProjectId == self.ParentProjectId }))
        {
            let idx  = self.arProjectsWithChildren.firstIndex(where: { $0.ProjectId == self.ParentProjectId }) ?? 0
            lvl = self.arProjectsWithChildren[idx].ActualProjectLevel! + 1
        }
        var params : [String : Any] = [AddProjectKeys.keyProjectName : self.txtProjectName.text!, AddProjectKeys.keyServiceType : "project", AddProjectKeys.keyProjectFlag : "\(self.SelectedFlag)", AddProjectKeys.keyProjectStatus : "\(self.SelectedStatus)", AddProjectKeys.keyProjectColor : self.selectedColorView.backgroundColor!.toHex() ?? "", AddProjectKeys.keyProjectParentId : "\(self.ParentProjectId)", AddProjectKeys.keyProjectLevel : "\(lvl)", AddProjectKeys.keyProjectDueDate : self.OnlyDate, AddProjectKeys.keyProjectDueDateTime : self.OnlyTime, AddProjectKeys.keyProjectReminder : self.lblReminder.title(for: .normal)!, AddProjectKeys.keyProjectRepeat : self.lblRepeat.title(for: .normal)!]
        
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
        
        // ["testUpload1" : self.CapturedImages[0], "testUpload2" : self.CapturedImages[1]]
        
        NetworkUtilities.shared.makePOSTwithMultipartFormDataRequest(with: API.baseURL + API.add_project_task_api, fromWhere: "", parameters: params, imageParameters: imgParams, VideoParameters : videoParams, DocumentParameters: documentParams, ImgData: nil, VideoData: nil) { (response) in
        
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
           
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    print("success")
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAddProjectDone), object: nil, userInfo: ["ShowMsg" : 1])
                    self.navigationController?.popToRootViewController(animated: false)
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
    
    @IBAction func btnStateClicked(_ sender: Any)
    {
        for btnState in self.vw_state_contanier.subviews
        {
            btnState.backgroundColor = .clear
        }
        
        let btnCurrent = sender as! UIButton
        btnCurrent.backgroundColor = UIColor.ColorCodes.addPrjFlgSelectionBgColor
        self.SelectedStatus = btnCurrent.tag
        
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
       let AddContactVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "AddContactVC") as! AddContactVC
       AddContactVC.arOnlyEmailIds = self.arOnlyEmailIds
       if(self.lblContactNames.title(for: .normal) != "No Member")
       {
            AddContactVC.arCurrentTags = self.lblContactNames.title(for: .normal)!.split(separator: ",").map(String.init)
       }
       AddContactVC.arInteractedContacts = self.arInteractedContacts
       self.navigationController?.pushViewController(AddContactVC, animated: false)
   }
    
    @IBAction func btnTagSelectionClicked(_ sender: Any)
    {
        let TagSelectionVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "TagSelectionVC") as! TagSelectionVC
        if(self.lblTagsName.title(for: .normal) != "No Tag")
        {
            TagSelectionVC.arCurrentTags = self.lblTagsName.title(for: .normal)!.split(separator: ",").map(String.init)
        }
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
    
    
    @IBAction func btnAttachmentClicked(_ sender: Any)
    {
        if(self.lblAttachmentCount.title(for: .normal) == "\(self.maximumAllowedAttachments) Attachments")
        {
            self.showMessageAlert(message: self.MessageMaximumAttachments)
            return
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
//             self.imagePicker.allowsEditing = false
//             self.imagePicker.sourceType = .photoLibrary
//             self.imagePicker.mediaTypes = [kUTTypeImage, kUTTypeMovie] as [String]
//             self.present(self.imagePicker, animated: true, completion: nil)
            
            self.customImagePicker.selectedAssets.removeAll()
            self.customImagePicker.reloadCollectionView()
            
            if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
            {
                let cnt  = Int(self.lblAttachmentCount.title(for: .normal)!.split(separator: " ")[0])
                self.customImagePicker.configure.maxSelectedAssets = (self.maximumAllowedAttachments - cnt!)
                    //+ self.selectedAssets.count
            }
            else
            {
                self.customImagePicker.configure.maxSelectedAssets = self.maximumAllowedAttachments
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
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any])
   {
       let mediaType = info[UIImagePickerController.InfoKey.mediaType] as AnyObject
       
       if mediaType as! String == kUTTypeImage as String
       {
           if (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) != nil
           {
               //            imageView.contentMode = .scaleAspectFit
               //            imageView.image = pickedImage
            
                let capturedImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
                //.fixOrientation()!.resized(withPercentage: 50)!
                self.arAttachmentMappingContainer.insert(("CapturedImages","\(self.CapturedImages.count)"),at: 0)
                self.CapturedImages.append(capturedImage.scaleAndRotateImages()!.jpegData(compressionQuality:
                1)!)
                  
            
                self.TotalAddedSize = self.TotalAddedSize + Double((self.CapturedImages.last!.count/1000000))
                print("image selected 1")
            
                if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
                {
                      let atCount = Int(self.lblAttachmentCount.title(for: .normal)?.split(separator: " ")[0] ?? "0")
                      let newCount = atCount! + 1
                      self.lblAttachmentCount.setTitle("\(newCount) Attachments", for: .normal)
                      self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                }
                else
                {
                       self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
                       self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                }
                //self.lblAttachmentCount.isHidden = false
             
                self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
                self.tblAttachmentList.reloadData()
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
                            self.arAttachmentMappingContainer.insert(("CapturedVideos","\(self.CapturedVidThumbs.count)"),at: 0)
                            self.CapturedVidThumbs.append(UIImage(cgImage:imageRef).scaleAndRotateImages()!)
                            self.CapturedVideos.append(uploadURL)
                            
                            let dt = try Data(contentsOf: uploadURL)
                            self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                            print("File size after compression: \(Double(dt.count / 1048576)) mb")
                        
                            DispatchQueue.main.async {
                                if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
                                {
                                    let atCount = Int(self.lblAttachmentCount.title(for: .normal)?.split(separator: " ")[0] ?? "0")
                                    let newCount = atCount! + 1
                                    self.lblAttachmentCount.setTitle("\(newCount) Attachments", for: .normal)
                                    self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                }
                                else
                                {
                                    self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
                                    self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                }
                                //self.lblAttachmentCount.isHidden = false
                                                          
                                self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
                                self.tblAttachmentList.reloadData()
                            }
                            
                          }catch{
                            
                        }
                    
                    } else {}

            })
       }
       
       self.dismiss(animated: true, completion: nil)
   }
   
   func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
       self.dismiss(animated: true, completion: nil)
   }
   
   public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
       guard let myURL = urls.first else {
           return
       }
       print("import result : \(myURL)")
       dismiss(animated: true, completion: nil)
    
      if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
      {
           let cnt  = Int(self.lblAttachmentCount.title(for: .normal)!.split(separator: " ")[0])
           if(urls.count > self.maximumAllowedAttachments - cnt!)
           {
                self.showMessageAlert(message: self.MessageMaximumAttachments)
                return
           }
      }
      else
      {
            if(urls.count > self.maximumAllowedAttachments)
            {
                self.showMessageAlert(message: self.MessageMaximumAttachments)
                return
            }
      }
    
       for kIdx in 0..<urls.count
       {
            do {
                    let dt = try Data(contentsOf: urls[kIdx])
                    self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
            }
            catch{}
            self.arAttachmentMappingContainer.insert(("Document","\(self.SelectedDocuments.count + kIdx)"),at: 0)
       }
       self.SelectedDocuments.append(contentsOf: urls)
      
       if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
       {
            let atCount = Int(self.lblAttachmentCount.title(for: .normal)?.split(separator: " ")[0] ?? "0")
            let newCount = atCount! + urls.count
            self.lblAttachmentCount.setTitle("\(newCount) Attachments", for: .normal)
            self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
       }
       else if(urls.count == 1)
       {
            self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
            self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
       }
       else
       {
            self.lblAttachmentCount.setTitle("\(urls.count) Attachments", for: .normal)
            self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
       }
    
       //self.lblAttachmentCount.isHidden = false
    
       self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
       self.tblAttachmentList.reloadData()
   }
   
   func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
       print("view was cancelled")
       dismiss(animated: true, completion: nil)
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
                        self.AddChildren(forProject: prj)
                    }
                    
                    if(self.isAddSubProject == true)
                    {
                        self.ParentProjectId = self.ProjectIdForAddSubProject
                        self.lblSelectedPrjName.setTitle(self.ProjectNameForAddSubProject, for: .normal)
                        self.lblSelectedPrjName.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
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
    
    func dismissPhotoPicker(withPHAssets: [PHAsset]) {
        
        // if you want to used phasset.
         self.selectedAssets = withPHAssets
        
        let manager = PHImageManager.default()
        let options = PHImageRequestOptions()
        options.version = .original
        options.isSynchronous = true
        
//        self.SelectedImages.removeAll()
//        self.SelectedVideos.removeAll()
//        self.SelectedVidThumbs.removeAll()
        for ast in withPHAssets
        {
            if(ast.mediaType == .image)
            {
                   manager.requestImageData(for: ast, options: options) { data, _, _, _ in
                    //scaleAndRotateImages()!.
                    //if(!self.SelectedImages.contains(UIImage(data: data!)!.resized(withMaxVal: 640)!.jpegData(compressionQuality:
                     //       1)!))
                       // {
                    
                            self.arAttachmentMappingContainer.insert(("SelectedImages","\(self.SelectedImages.count)"),at: 0)
                            let fname = ast.value(forKey: "filename") as! String
                            self.SelectedImageNames.append(fname)
                            self.SelectedImages.append(UIImage(data: data!)!.resized(withMaxVal: 640)!.jpegData(compressionQuality: 1)!)
                            self.TotalAddedSize = self.TotalAddedSize + Double((data!.count/1000000))
                                
                                if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
                                {
                                    let atCount = Int(self.lblAttachmentCount.title(for: .normal)?.split(separator: " ")[0] ?? "0")
                                    let newCount = atCount! + 1
                                    
                                   //let newCount = self.CapturedImages.count + self.SelectedImages.count + self.selectedAssets.count + self.SelectedDocuments.count
                                    self.lblAttachmentCount.setTitle("\(newCount) Attachments", for: .normal)
                                    self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                }
                                else // if(self.selectedAssets.count == 1)
                                {
                                   self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
                                    self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                }
//                                else
//                                {
//                                    self.lblAttachmentCount.setTitle("\(self.selectedAssets.count) Attachments", for: .normal)
//                                }
                                //self.lblAttachmentCount.isHidden = false
                                
                                self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
                                self.tblAttachmentList.reloadData()
                       // }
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
                    
                        //if(!self.SelectedOriginalVideos.contains(localVideoUrl))
                        //{
                    
                            let uploadURL = URL.init(fileURLWithPath: "\(NSTemporaryDirectory())\(NSUUID().uuidString).mov")
                    
                            self.compressVideo(localVideoUrl, outputURL: uploadURL, handler: {completion  in

                                if completion?.status == .completed {
                                    //  selected_Video_compress_Data = Data(contentsOf: uploadURL)
                                    do {
                                         
                                        let asset = AVAsset(url: localVideoUrl)
                                        let imageGenerator = AVAssetImageGenerator(asset: asset)
                                        imageGenerator.appliesPreferredTrackTransform = true
                                        let time = CMTimeMake(value: 0, timescale: 1)
                                        let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                                    self.arAttachmentMappingContainer.insert(("SelectedVideos","\(self.SelectedVidThumbs.count)"),at: 0)
                                        self.SelectedVidThumbs.append(UIImage(cgImage:imageRef))
                                        self.SelectedVideos.append(uploadURL)
                                        self.SelectedVideoNames.append(fname)
                                        self.SelectedOriginalVideos.append(localVideoUrl)
                                    
                                        let dt = try Data(contentsOf: uploadURL)
                                        self.TotalAddedSize = self.TotalAddedSize + Double((dt.count/1000000))
                                        print("File size AFTER compression: \(Double(dt.count / 1048576)) mb")
                                       
                                        DispatchQueue.main.async {
                                            if(self.lblAttachmentCount.title(for: .normal) != "No Attachment")
                                            {
                                                let atCount = Int(self.lblAttachmentCount.title(for: .normal)?.split(separator: " ")[0] ?? "0")
                                                //let newCount = self.CapturedImages.count + self.SelectedImages.count + self.selectedAssets.count + self.SelectedDocuments.count
                                                let newCount = atCount! + 1
                                                self.lblAttachmentCount.setTitle("\(newCount) Attachments", for: .normal)
                                                self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                            }
                                            else //if(self.selectedAssets.count == 1)
                                            {
                                                self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
                                                self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
                                            }
//                                            else
//                                            {
//                                            self.lblAttachmentCount.setTitle("\(self.selectedAssets.count) Attachments", for: .normal)
//                                            }
                                            //self.lblAttachmentCount.isHidden = false
                                        
                                            self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
                                            self.tblAttachmentList.reloadData()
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
    
    func didExceedMaximumNumberOfSelection(picker: TLPhotosPickerViewController) {
        let alert = UIAlertController(title: "Selection Limit", message: self.MessageMaximumAttachments, preferredStyle: .alert)
        //"You can select only upto 5 medias."
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
        picker.present(alert, animated: true, completion: nil)
        //self.showMessageAlert("Selection Limit", message: "You can select only upto 5 medias.")
    }
    
    @objc func btnRemoveAttachmentClicked(_ sender: Any)
    {
        let btn = sender as! UIButton
        let type = self.arAttachmentMappingContainer[btn.tag].0
        let idx = self.arAttachmentMappingContainer[btn.tag].1
        if(type == "Document")
        {
               self.SelectedDocuments.remove(at: Int(idx)!)
               self.arAttachmentMappingContainer.remove(at: btn.tag)
        }
        else if(type == "CapturedImages")
        {
             self.CapturedImages.remove(at: Int(idx)!)
             self.arAttachmentMappingContainer.remove(at: btn.tag)
        }
        else if(type == "CapturedVideos")
        {
            self.CapturedVideos.remove(at: Int(idx)!)
            self.CapturedVidThumbs.remove(at: Int(idx)!)
            self.arAttachmentMappingContainer.remove(at: btn.tag)
        }
        else if(type == "SelectedImages")
        {
             self.SelectedImages.remove(at: Int(idx)!)
             self.SelectedImageNames.remove(at : Int(idx)!)
             self.arAttachmentMappingContainer.remove(at: btn.tag)
        }
        else if(type == "SelectedVideos")
        {
            self.SelectedVideos.remove(at: Int(idx)!)
            self.SelectedVidThumbs.remove(at: Int(idx)!)
            self.SelectedVideoNames.remove(at : Int(idx)!)
            self.arAttachmentMappingContainer.remove(at: btn.tag)
        }
                       
          for k in 0..<self.arAttachmentMappingContainer.count
          {
               var obj = self.arAttachmentMappingContainer[k]
               if(obj.0 == type && Int(obj.1)! > Int(idx)! )
               {
                   obj.1 = "\(Int(obj.1)! - 1)"
                   self.arAttachmentMappingContainer[k] = obj
               }
          }
        
         if(self.arAttachmentMappingContainer.count == 0)
         {
              //self.lblAttachmentCount.isHidden = true
              self.lblAttachmentCount.setTitle("No Attachment", for: .normal)
              self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.addPrjLightGrayColor, for: .normal)
         }
         else if(self.arAttachmentMappingContainer.count == 1)
         {
              self.lblAttachmentCount.setTitle("1 Attachment", for: .normal)
              //self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
         }
         else
         {
              self.lblAttachmentCount.setTitle("\(self.arAttachmentMappingContainer.count) Attachments", for: .normal)
              //self.lblAttachmentCount.setTitleColor(UIColor.ColorCodes.themeBlkColor, for: .normal)
         }
        
       self.cns_tblAttachmentHeight.constant = (CGFloat(self.CapturedImages.count + self.CapturedVideos.count + self.SelectedImages.count + self.SelectedVideos.count) * CGFloat(150.0)) + (CGFloat(self.SelectedDocuments.count) * CGFloat(55.0))
        self.tblAttachmentList.reloadData()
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
    
    
     
    //MARK:- QLPreviewController Datasource
     
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return self.previewItem as QLPreviewItem
    }

    
}
