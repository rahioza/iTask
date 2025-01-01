//
//  CommentListVC.swift
//  iTask
//
//  Created by Intelli on 2020-01-06.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import SDWebImage
import AVFoundation
import IQKeyboardManagerSwift
import MobileCoreServices
import AVKit

class CommentListVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIGestureRecognizerDelegate, UISearchBarDelegate {

    @IBOutlet weak var tblCommentList: UITableView!
    @IBOutlet weak var lblProjectName: UILabel!
    @IBOutlet weak var lblMembersName: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var vw_header: UIView!
    @IBOutlet weak var vw_txt_Comment: UIView!
    @IBOutlet var scrBar: UISearchBar!
    @IBOutlet var txtComment: UITextField!
    @IBOutlet weak var cns_txtComment_height : NSLayoutConstraint!
    @IBOutlet weak var vw_attachment: UIView!
    @IBOutlet weak var btn_remove_attachment: UIButton!
    @IBOutlet weak var btn_add_attachment: UIButton!
    @IBOutlet weak var img_attachment: UIImageView!
    @IBOutlet weak var cns_img_height : NSLayoutConstraint!
    @IBOutlet weak var cns_img_width : NSLayoutConstraint!
    @IBOutlet var cns_vw_header_height: NSLayoutConstraint!
    @IBOutlet weak var lblPageTitle: UILabel!
    
    let MessageMaximumImageFileSize = "Image size must be less than 5 MB."
    let MessageMaximumVideoFileSize = "Video size must be less than 10 MB."
    let MaxImageFilesSizeInMB = 5.0
    let MaxVideoFilesSizeInMB = 10.0
    let imagePicker = UIImagePickerController()
    var arComments: [clsComment] = []
    var ProjectTaskId = 0
    var PrjName = ""
    var MemberNames = ""
    var isReplyMode = false
    var isEditComment = false
    var SelectedIndexForOperations = 0
    var SelectedImage : Data? = nil
    var SelectedVideo : URL? = nil
    var SelectedVidThumb : UIImage? = nil
    var type = ""
    var level = 0
    var isCreator = 0
    var isAssignedToMe = 0
    var arSearchedComments : [clsComment] = []
    var isInSearchMode = false
    
      override func viewDidLoad()
      {
          super.viewDidLoad()
        
         if(UIDevice.current.userInterfaceIdiom == .pad)
         {
                self.cns_txtComment_height.constant = 45
                self.cns_vw_header_height.constant = 56
         }
        
        self.imagePicker.delegate = self
        self.vw_txt_Comment.layer.cornerRadius = self.cns_txtComment_height.constant/2
         
         let textFieldInsideSearchBar = self.scrBar.value(forKey: "searchField") as? UITextField

         textFieldInsideSearchBar?.textColor = UIColor.ColorCodes.themeBlkColor
         textFieldInsideSearchBar?.font = ((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)
         textFieldInsideSearchBar?.backgroundColor = UIColor.ColorCodes.addPrjSeperatorVwColor
                 
         self.txtComment.attributedPlaceholder = NSAttributedString(string: "Write a comment",
                                                                         attributes: [NSAttributedString.Key.foregroundColor: UIColor.ColorCodes.txtaddTaskColor,NSAttributedString.Key.font:((UIDevice.current.userInterfaceIdiom == .pad) ? UIFont(name: "Helvetica", size: 21)! : UIFont(name: "Helvetica", size: 16)!)])
        
          self.tblCommentList.register(UINib(nibName: "CommentListTblCell", bundle: nil), forCellReuseIdentifier: "CommentListTblCell")
                
          self.lblProjectName.text = self.PrjName.uppercased()
          self.lblMembersName.text = self.MemberNames
          self.callCommentListService()
        
          NotificationCenter.default.addObserver(self, selector: #selector(UpdateCommentList), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyUpdateCommentList), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyProjectTaskDeleted), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(ProjectTaskDeleted), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromProject), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(RemovedFromTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyRemovedFromTask), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(AssignedTask), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyAssignedTask), object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(OtherMembersUpdated), name: NSNotification.Name(rawValue: NotificationNamesConstant.keyOtherMembersUpdated), object: nil)
          // Do any additional setup after loading the view.
      }
    
      @objc func OtherMembersUpdated(notification : NSNotification)
      {
          if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "task")
          {
                if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyTaskId] as? Int)
                {
                       self.lblMembersName.text = (notification.userInfo![PushNotificationKeysConstant.keyMembers] as? [String])!.joined(separator: ",")
                }
          }
          else if(notification.userInfo![PushNotificationKeysConstant.keySubType] as! String == "project")
          {
                if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as? Int)
                {
                       self.lblMembersName.text = (notification.userInfo![PushNotificationKeysConstant.keyMembers] as? [String])!.joined(separator: ",")
                }
          }
      }
    
      @objc func AssignedTask(notification : NSNotification)
      {
            //self.isAssignedToMe = 1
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
    
      override func viewWillAppear(_ animated: Bool)
      {
         super.viewWillAppear(animated)
         IQKeyboardManager.shared.enableAutoToolbar = false
      }
    
      override func viewWillDisappear(_ animated: Bool)
      {
        super.viewWillDisappear(animated)
        IQKeyboardManager.shared.enableAutoToolbar = true
      }
      
      @IBAction func btnBack_Clicked(_ sender: Any)
      {
          self.navigationController?.popViewController(animated: false)
      }
      
      @IBAction func btnMore_Clicked(_ sender: Any)
      {
           
      }
      
      func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
      {
        return (self.isInSearchMode) ? self.arSearchedComments.count :  self.arComments.count
      }

      @IBAction func ImgClickedPerformed(_ sender : UITapGestureRecognizer)
      {
            let idx = sender.view?.tag
            let objCmt = (self.isInSearchMode) ? self.arSearchedComments[idx!] :  self.arComments[idx!]
            if(objCmt.DocumentType == "video")
            {
                let videoURL = URL(string: objCmt.DocumentURL.ChangeSpacetoPer20())
                let player = AVPlayer(url: videoURL!)
                let playerViewController = AVPlayerViewController()
                playerViewController.player = player
                self.present(playerViewController, animated: true) {
                    playerViewController.player!.play()
                }
            }
            else
            {
                let FullImgVC = StoryBoardConstant.DASHBOARD_STORYBOARD.instantiateViewController(withIdentifier: "FullmageVC") as! FullmageVC
                FullImgVC.imgURL = objCmt.DocumentURL.ChangeSpacetoPer20()
                self.navigationController?.pushViewController(FullImgVC, animated: false)
            }
      }

      func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
      {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CommentListTblCell", for: indexPath) as! CommentListTblCell
            cell.selectionStyle = .none
            
            if(UIDevice.current.userInterfaceIdiom == .pad) { cell.cns_date_width.constant = 170}
            let CmtObj = (self.isInSearchMode) ? self.arSearchedComments[indexPath.row] : self.arComments[indexPath.row]
                    
            cell.lblCommentorName.text = CmtObj.CommentBy
            cell.lblCommentDate.text = String(CmtObj.CommentDateTime)
            cell.lblCommentText.text = CmtObj.CommentText
        
            cell.btnReply.tag = indexPath.row
            cell.btnReply.addTarget(self, action: #selector(btnReplyClicked(_:)), for: .touchUpInside)
            cell.tag = indexPath.row
            cell.LongPressGesture.delegate = self
            cell.LongPressGesture.addTarget(self, action: #selector(LongPressPerformed(_:)))
            cell.TapGesture.addTarget(self, action: #selector(ImgClickedPerformed(_:)))
        
                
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
            
            if(CmtObj.DocumentType == "video")
            {
                cell.btnPlay.isHidden = false
                //cell.imgComment!.sd_imageIndicator = SDWebImageActivityIndicator.gray
                cell.imgComment!.sd_setImage(with: URL(string: CmtObj.DocumentThumbURL.ChangeSpacetoPer20() )!, placeholderImage: nil, options: .refreshCached, completed: { (image, err, cacheType, url) in
                
                        if let img = image
                        {
                            cell.cns_img_width.constant = (img.size.width * cell.cns_img_height.constant)/img.size.height
                                  //.scaleAndRotateImages()
                        }
                })
                
//                if(CmtObj.DocumentThumb != nil)
//                {
//                        cell.imgComment.image = CmtObj.DocumentThumb
//                        cell.cns_img_width.constant = (cell.imgComment.image!.size.width * cell.cns_img_height.constant)/cell.imgComment.image!.size.height
//                      //  cell.layoutIfNeeded()
//                }
//                else
//                {
//                      do {
//                            let asset = AVAsset(url: URL(string:  CmtObj.DocumentURL.ChangeSpacetoPer20())!)
//                            let imageGenerator = AVAssetImageGenerator(asset: asset)
//                            imageGenerator.appliesPreferredTrackTransform = true
//                            let time = CMTimeMake(value: 0, timescale: 1)
//                            let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
//                            cell.imgComment.image = UIImage(cgImage:imageRef)
//                            CmtObj.DocumentThumb = cell.imgComment.image
//
//
//                            cell.cns_img_width.constant = (cell.imgComment.image!.size.width * cell.cns_img_height.constant)/cell.imgComment.image!.size.height
//                           // cell.layoutIfNeeded()
//
//                        }
//                      catch{}
//                }
            }
            else if(CmtObj.DocumentType == "image")
            {

                cell.imgComment!.sd_setImage(with: URL(string: CmtObj.DocumentURL.ChangeSpacetoPer20())!, placeholderImage: nil, options: .refreshCached, completed: { (image, err, cacheType, url) in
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
      
      @objc func btnReplyClicked(_ sender: Any)
      {
          if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
          {
              self.showMessageAlert(message: "You are not allowed to add reply.")
              return
          }
          else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
          {
              self.showMessageAlert(message: "You are not allowed to add reply.")
              return
          }
          else if(self.type == "task" &&  self.isCreator == 0)
          {
              if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
                  {
                      self.showMessageAlert(message: "You are not allowed to add reply.")
                      return
                  }
                  else if(self.isAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyTaskMembers)
                  {
                      self.showMessageAlert(message: "You are not allowed to add reply.")
                      return
                  }
          }
        
         
          let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblCommentList)
          if let indexPath = self.tblCommentList.indexPathForRow(at: hitPoint)
          {
              self.SelectedIndexForOperations = indexPath.row
              self.txtComment.text = ""
              self.txtComment.becomeFirstResponder()
              self.isReplyMode = true
              self.removeAttachment()
          }
      }
    
      @objc func UpdateCommentList(notification : NSNotification)
      {
            if(self.ProjectTaskId == notification.userInfo![PushNotificationKeysConstant.keyId] as! Int)
            {
                self.callCommentListService()
            }
      }
    
     func setPageTitle()
     {
        if(self.arComments.count > 0)
        {
            self.lblPageTitle.text = "Comments"
            self.scrBar.isHidden = false
        }
        else
        {
            self.lblPageTitle.text = "No Comments"
            self.scrBar.text = ""
            self.scrBar.resignFirstResponder()
            self.scrBar.isHidden = true
        }
     }
    
      @objc func callCommentListService()
      {
              self.view.isUserInteractionEnabled = false
              self.act_indicator.startAnimating()
              NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.comment_list_api, parameters: [CommentListParam.keyProjectTaskId : self.ProjectTaskId]) { (response) in
                 
                  self.view.isUserInteractionEnabled = true
                  self.act_indicator.stopAnimating()
             
                  if (response.error == nil)
                  {
                      if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                      {
                          print("success")
                        
                        self.removeSearchMode()
                        self.arComments.removeAll()
                        self.isReplyMode = false
                        self.isEditComment = false
                        self.SelectedIndexForOperations = 0
                        self.SelectedImage = nil
                        self.SelectedVideo = nil
                        self.SelectedVidThumb = nil
                          
                        self.arComments.append(contentsOf: response.result[MainResponseCodeConstant.keyCommentList].arrayValue.compactMap(clsComment.init))
                        self.tblCommentList.reloadData()
                          
                          let arMembers : [String] = response.result[MainResponseCodeConstant.keyMembersList].arrayValue.map({ $0.stringValue })
                           self.lblMembersName.text = arMembers.joined(separator: ",")
                           self.type = response.result[MainResponseCodeConstant.keyProjectTaskType].stringValue
                           self.level = response.result[MainResponseCodeConstant.keyProjectLevel].intValue
                           self.isCreator = response.result[MainResponseCodeConstant.keyIsCreator].intValue
                            self.isAssignedToMe = response.result[MainResponseCodeConstant.keyIsAssignedToMe].intValue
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
                
                self.setPageTitle()
              }
      }
    
     func callDeleteCommentService()
     {
            let cmtObj = (self.isInSearchMode) ? self.arSearchedComments[self.SelectedIndexForOperations] : self.arComments[self.SelectedIndexForOperations]
        
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.delete_comment_api, parameters: [DeleteCommentParam.keyCommentId : cmtObj.CommentId!]) { (response) in
                
                 self.view.isUserInteractionEnabled = true
                 self.act_indicator.stopAnimating()
            
                 if(response.error == nil)
                 {
                     if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                     {
                        let level = cmtObj.CommentLevel
//                        if(self.isInSearchMode)
//                        {
//                            self.arSearchedComments.remove(at: self.SelectedIndexForOperations)
//                            self.arComments.remove(at: self.arComments.enumerated().filter({ $0.element.CommentId == cmtObj.CommentId }).map({ $0.offset })[0])
//                        }
//                        else
//                        {
//                            self.arComments.remove(at: self.SelectedIndexForOperations)
//                        }
                        
                        if(level == 2)
                        {
                           // self.tblCommentList.deleteRows(at: [IndexPath(item: self.SelectedIndexForOperations, section: 0)], with: .none)
                            self.view.makeToast("Comment Deleted Successfully.")
                        }
                        else
                        {
                            if(self.isInSearchMode)
                            {
                                var Indexes = self.arSearchedComments.enumerated().filter({ $0.element.CommentParentId ==  cmtObj.CommentId! }).map({ $0.offset })
                                if(Indexes.count > 0)
                                {
//                                    self.arSearchedComments.remove(at: Indexes)
//                                    self.tblCommentList.reloadData()
                                    self.view.makeToast("Comment and Replies Deleted Successfully.")
                                }
                                else
                                {
                                   // self.tblCommentList.deleteRows(at: [IndexPath(item: self.SelectedIndexForOperations, section: 0)], with: .none)
                                    self.view.makeToast("Comment Deleted Successfully.")
                                }
                                
                                Indexes = self.arComments.enumerated().filter({ $0.element.CommentParentId ==  cmtObj.CommentId! }).map({ $0.offset })
//                                if(Indexes.count > 0)
//                                {
//                                    self.arComments.remove(at: Indexes)
//                                }
                            }
                            else
                            {
                                let Indexes = self.arComments.enumerated().filter({ $0.element.CommentParentId ==  cmtObj.CommentId! }).map({ $0.offset })
                                if(Indexes.count > 0)
                                {
//                                    self.arComments.remove(at: Indexes)
//                                    self.tblCommentList.reloadData()
                                    self.view.makeToast("Comment and Replies Deleted Successfully.")
                                }
                                else
                                {
//                                    self.tblCommentList.deleteRows(at: [IndexPath(item: self.SelectedIndexForOperations, section: 0)], with: .none)
                                    self.view.makeToast("Comment Deleted Successfully.")
                                }
                            }
                           
                        }
                        
                        self.setPageTitle()
                        
//                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyCmtCount:  self.arComments.count, "ProjectTaskId" : self.ProjectTaskId])
                          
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
    
    @IBAction func btnRemoveAttachment_Clicked(_ sender: Any)
    {
        self.removeAttachment()
    }
    
    func removeAttachment()
    {
         self.vw_attachment.isHidden = true
         self.SelectedImage = nil
         self.SelectedVideo = nil
         self.btn_add_attachment.isUserInteractionEnabled = true
    }
    
     @IBAction func btnAddAttachment_Clicked(_ sender: Any)
     {
        if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to add comment.")
            return
        }
        else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
        {
            self.showMessageAlert(message: "You are not allowed to add comment.")
            return
        }
        else if(self.type == "task" &&  self.isCreator == 0)
        {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
            {
                self.showMessageAlert(message: "You are not allowed to add comment.")
                return
            }
            else if(self.isAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyTaskMembers)
            {
                self.showMessageAlert(message: "You are not allowed to add comment.")
                return
            }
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
                 self.imagePicker.allowsEditing = false
                 self.imagePicker.sourceType = .photoLibrary
                 self.imagePicker.mediaTypes = [kUTTypeImage, kUTTypeMovie] as [String]
                 self.present(self.imagePicker, animated: true, completion: nil)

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
    
     @IBAction func btAddComment_Clicked(_ sender: Any)
     {
        if(self.txtComment.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            self.showMessageAlert(message: "Please enter Comment.")
        }
        else
        {
            if(self.isReplyMode)
            {
                let cmtObj = (self.isInSearchMode) ? self.arSearchedComments[self.SelectedIndexForOperations] : self.arComments[self.SelectedIndexForOperations]
              if(cmtObj.CommentLevel == 2)
              {
                    self.CallAddCommentService(parentId : cmtObj.CommentParentId, level: cmtObj.CommentLevel)
              }
              else
              {
                self.CallAddCommentService(parentId : cmtObj.CommentId, level: cmtObj.CommentLevel)
              }
            }
            else if(self.isEditComment)
            {
                self.callEditCommentService()
            }
            else
            {
                self.CallAddCommentService(parentId : 0, level: 0)
            }
        }
     }
    
    func textFieldDidBeginEditing(_ textField: UITextField)
    {
       if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
       {
           self.showMessageAlert(message: "You are not allowed to add comment.")
           textField.resignFirstResponder()
       }
       else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
       {
           self.showMessageAlert(message: "You are not allowed to add comment.")
           textField.resignFirstResponder()
       }
       else if(self.type == "task" &&  self.isCreator == 0)
       {
            if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyCreator)
            {
                self.showMessageAlert(message: "You are not allowed to add comment.")
                textField.resignFirstResponder()
            }
            else if(self.isAssignedToMe == 0 && AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyAddComment]!.stringValue == PermissionTo.keyTaskMembers)
            {
                self.showMessageAlert(message: "You are not allowed to add comment.")
                 textField.resignFirstResponder()
            }
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if(self.isEditComment)
        {
            self.txtComment.text = ""
            self.btn_add_attachment.isUserInteractionEnabled = true
        }
        textField.resignFirstResponder()
        self.isReplyMode = false
        self.isEditComment = false
        return true
    }
    
    
    func CallAddCommentService(parentId : Int, level : Int)
      {
        
          self.view.endEditing(true)
          self.view.isUserInteractionEnabled = false
          self.act_indicator.startAnimating()
          
          let params : [String : Any] = [AddCommentParam.keyProjectTaskId : "\(self.ProjectTaskId)", AddCommentParam.keyComment : self.txtComment.text!, AddCommentParam.keyParentId : "\(parentId)"]
                 
          // ["testUpload1" : self.CapturedImages[0], "testUpload2" : self.CapturedImages[1]]
          
        NetworkUtilities.shared.makePOSTwithMultipartFormDataRequest(with: API.baseURL + API.add_comment_api, fromWhere: "", parameters: params, imageParameters: [:], VideoParameters : [:], DocumentParameters: [:], ImgData: self.SelectedImage, VideoData: self.SelectedVideo) { (response) in
          
              self.view.isUserInteractionEnabled = true
              self.act_indicator.stopAnimating()
              self.txtComment.text = ""
              self.vw_attachment.isHidden = true
              self.SelectedImage = nil
              self.SelectedVideo = nil
              self.btn_add_attachment.isUserInteractionEnabled = true
            
              if (response.error == nil)
              {
                  if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                  {
                    
                    //var idx = 0
                    var toastText = "Comment Added Successfully."
                    if(self.isReplyMode)
                    {
//                        var originalIndex = self.SelectedIndexForOperations
//                        if(self.isInSearchMode)
//                        {
//                            originalIndex = self.arComments.enumerated().filter({ $0.element.CommentId == self.arSearchedComments[self.SelectedIndexForOperations].CommentId }).map({ $0.offset })[0]
//                        }
//                        if(level == 1)
//                        {
//                            idx = originalIndex + 1
//                        }
//                        else
//                        {
//                            let arOff = self.arComments.prefix(originalIndex).enumerated().filter({ $0.element.CommentLevel == 1 }).map({ $0.offset })
//                            idx = arOff.last! + 1
//                        }
                        toastText = "Reply Added Successfully."
                    }
                
                   // self.arComments.insert(clsComment(fromJson: response.result[MainResponseCodeConstant.keyCommentList]), at: idx)

                    self.removeSearchMode()
                    //self.tblCommentList.reloadData()
                    self.setPageTitle()
                    
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                        self.tblCommentList.reloadRows(at: [IndexPath.init(row: idx, section: 0)], with: .none)
//                      //  self.tblCommentList.reloadData()
//                    }
                                            
//                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationNamesConstant.keyCommentCountUpdated), object: nil, userInfo: [PushNotificationKeysConstant.keyCmtCount:  self.arComments.count, "ProjectTaskId" : self.ProjectTaskId])
                    self.view.makeToast(toastText)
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
            
              self.isReplyMode = false
          }
      }
    
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any])
    {
        let mediaType = info[UIImagePickerController.InfoKey.mediaType] as AnyObject
        
        if mediaType as! String == kUTTypeImage as String
        {
            if (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) != nil
            {

                 let cImage = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
                 //.fixOrientation()!.resized(withPercentage: 50)!
                var sImage = cImage
                if(picker.sourceType == .camera)
                {
                    sImage = cImage.scaleAndRotateImages()!
                    self.SelectedImage = (sImage.jpegData(compressionQuality:1)!)
                }
                else
                {
                    self.SelectedImage = (cImage.jpegData(compressionQuality:1)!)
                }

               if(Double(self.SelectedImage!.count/1000000) > self.MaxImageFilesSizeInMB)
               {
                   self.showMessageAlert(message: self.MessageMaximumImageFileSize)
               }
               else
               {
                    self.vw_attachment.isHidden = false
                    if(sImage.size.height > sImage.size.width)
                    {
                        self.cns_img_height.constant = 80
                        self.cns_img_width.constant = (80 * sImage.size.width)/sImage.size.height
                    }
                    else
                    {
                        self.cns_img_width.constant = 80
                        self.cns_img_height.constant = (80 * sImage.size.height)/sImage.size.width
                    }
                
                    self.img_attachment.image =  sImage
                    self.img_attachment.layoutIfNeeded()
                    self.btn_add_attachment.isUserInteractionEnabled = false
               }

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
                             self.SelectedVideo = uploadURL
                            
                              let asset = AVAsset(url: videoURL!)
                              let imageGenerator = AVAssetImageGenerator(asset: asset)
                              imageGenerator.appliesPreferredTrackTransform = true
                              let time = CMTimeMake(value: 0, timescale: 1)
                              let imageRef = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                              self.SelectedVidThumb = UIImage(cgImage:imageRef).scaleAndRotateImages()!

                             let dt = try Data(contentsOf: uploadURL)
                             print("File size after compression: \(Double(dt.count / 1048576)) mb")

                             DispatchQueue.main.async {

                                    if(Double(dt.count/1000000) > self.MaxVideoFilesSizeInMB)
                                    {
                                        self.showMessageAlert(message: self.MessageMaximumVideoFileSize)
                                    }
                                    else
                                    {
                                        if(self.SelectedVidThumb!.size.height > self.SelectedVidThumb!.size.width)
                                          {
                                              self.cns_img_height.constant = 80
                                              self.cns_img_width.constant = (80 * self.SelectedVidThumb!.size.width)/self.SelectedVidThumb!.size.height
                                          }
                                          else
                                          {
                                              self.cns_img_width.constant = 80
                                              self.cns_img_height.constant = (80 * self.SelectedVidThumb!.size.height)/self.SelectedVidThumb!.size.width
                                          }
                                        
                                        self.vw_attachment.isHidden = false
                                        self.img_attachment.image =  self.SelectedVidThumb
                                        self.img_attachment.layoutIfNeeded()
                                        self.btn_add_attachment.isUserInteractionEnabled = false
                                    }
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
    
    func compressVideo(_ inputURL: URL?, outputURL: URL?, handler completion: @escaping (AVAssetExportSession?) -> Void)
    {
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
    
    @IBAction func LongPressPerformed(_ sender: UILongPressGestureRecognizer)
    {
        if (sender.state == .began)
        {
            self.SelectedIndexForOperations = sender.view!.tag
            self.view.endEditing(true)
            self.isReplyMode = false
            self.isEditComment = false
            self.removeAttachment()
            self.txtComment.text = ""
            
            let cmtObj = (self.isInSearchMode) ? self.arSearchedComments[self.SelectedIndexForOperations] : self.arComments[self.SelectedIndexForOperations]
            
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

            let cmAction  = UIAlertAction(title: "Edit", style: .default , handler:{ (UIAlertAction)in
                
            
                if(cmtObj.CommentByUserId == Int(AppDelegate.sharedDelegate().UserId))
                {
                    self.txtComment.text = cmtObj.CommentText
                    self.txtComment.becomeFirstResponder()
                    self.isEditComment = true
                    self.removeAttachment()
                    self.btn_add_attachment.isUserInteractionEnabled = false
                }
                else
                {
                    self.showMessageAlert(message: "You are not allowed to edit other user's comment.")
                }
                
            })
            alert.addAction(cmAction)

            alert.addAction(UIAlertAction(title: "Delete", style: .default , handler: DeleteConfirm))
                   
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
    }
    
    func DeleteConfirm(alert: UIAlertAction!)
    {
        var AllowedToDelete = false
        let cmtObj = (self.isInSearchMode) ? self.arSearchedComments[self.SelectedIndexForOperations] : self.arComments[self.SelectedIndexForOperations]
        
        if(cmtObj.CommentByUserId == Int(AppDelegate.sharedDelegate().UserId))
        {
            AllowedToDelete = true
        }
        else
        {
               if(self.type == "project" && self.level == 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().ProjectPermission[PermissionNames.keyDeleteComment]!.stringValue == PermissionTo.keyCreator)
               {
               }
               else if(self.type == "project" && self.level > 1 && self.isCreator == 0 && AppDelegate.sharedDelegate().SubProjectPermission[PermissionNames.keyDeleteComment]!.stringValue == PermissionTo.keyCreator)
               {
               }
               else if(self.type == "task" &&  self.isCreator == 0)
               {
                if(AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDeleteComment]!.stringValue == PermissionTo.keyCreator)
                    {
                    }
                    else if(self.isAssignedToMe == 0 &&  AppDelegate.sharedDelegate().TaskPermission[PermissionNames.keyDeleteComment]!.stringValue == PermissionTo.keyTaskMembers)
                    {
                    }
                    else
                    {
                         AllowedToDelete = true
                    }
               }
               else
               {
                    AllowedToDelete = true
               }
        }
        
        if(AllowedToDelete)
        {
             let alert = UIAlertController(title: "Delete Confirmation", message: "Are you sure to delete this comment?", preferredStyle: .alert)
                      
             let YesAction = UIAlertAction(title: "Yes", style: .default, handler:{ (action)in
                                     
                                           self.callDeleteCommentService()
                                     })
             alert.addAction(YesAction)
               
             alert.addAction(UIAlertAction(title: "No", style: .default, handler:{ (action)in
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
        else
        {
            self.showMessageAlert(message: "You are not allowed to delete other user's comment.")
        }
    }
    
    func callEditCommentService()
    {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            let cmtObj = (self.isInSearchMode) ? self.arSearchedComments[self.SelectedIndexForOperations] : self.arComments[self.SelectedIndexForOperations]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.edit_comment_api, parameters: [EditCommentParam.keyCommentId :cmtObj.CommentId!,EditCommentParam.keyComment : self.txtComment.text!]) { (response) in
               
                self.view.isUserInteractionEnabled = true
                self.act_indicator.stopAnimating()
                self.btn_add_attachment.isUserInteractionEnabled = true
              
                if (response.error == nil)
                {
                    if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                    {
                                            
                        cmtObj.CommentText = self.txtComment.text
                        if(self.isInSearchMode)
                        {
                            self.arComments.filter({ $0.CommentId == cmtObj.CommentId }).forEach({ $0.CommentText = self.txtComment.text })
                        }
                        self.tblCommentList.reloadRows(at:  [IndexPath(item: self.SelectedIndexForOperations, section: 0)], with: .none)
                                               
                        self.view.makeToast("Comment Edited Successfully.")
                       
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
            
                self.txtComment.text = ""
                self.isEditComment = false
                self.txtComment.resignFirstResponder()
            }
        
        
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
             self.scrBar.resignFirstResponder()
     }
         
     func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        self.removeSearchMode()
        self.tblCommentList.reloadData()
     }
    
     func removeSearchMode()
     {
        self.isInSearchMode = false
        self.scrBar.resignFirstResponder()
        self.scrBar.text = ""
     }
    
     func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String)
     {
            if(searchText.count > 0)
            {
                self.arSearchedComments = self.arComments.filter({ ($0.CommentText.lowercased().contains(searchText.lowercased()) || $0.CommentBy.lowercased().contains(searchText.lowercased()) || $0.CommentDateTime.lowercased().contains(searchText.lowercased())) })
                self.isInSearchMode = true
                self.tblCommentList.reloadData()
            }
            else
            {
                self.arSearchedComments = self.arComments
                self.tblCommentList.reloadData()
            }
     }
    
     @objc func PlayCommentVideo(_ sender : Any)
     {
         let hitPoint = (sender as! UIButton).convert(CGPoint.zero, to: self.tblCommentList)
         if let indexPath = self.tblCommentList.indexPathForRow(at: hitPoint)
         {
             let objCmt = (self.isInSearchMode) ? self.arSearchedComments[indexPath.row] :  self.arComments[indexPath.row]
             let videoURL = URL(string: objCmt.DocumentURL.ChangeSpacetoPer20())
             let player = AVPlayer(url: videoURL!)
             let playerViewController = AVPlayerViewController()
             playerViewController.player = player
             self.present(playerViewController, animated: true) {
                 playerViewController.player!.play()
             }
         }
     }

}
