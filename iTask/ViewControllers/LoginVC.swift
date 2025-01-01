//
//  LoginVC.swift
//  iTask
//
//  Created by Intelli on 2019-08-19.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class LoginVC: UIViewController {

    @IBOutlet weak var vw_txtEmailContainer: UIView!
    @IBOutlet weak var vw_txtPsdContainer: UIView!
    @IBOutlet weak var btnSignIn: UIButton!
    @IBOutlet weak var txtEmailId: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_LogoWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_txtHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconLeft: NSLayoutConstraint!
    @IBOutlet weak var cns_logoBottom: NSLayoutConstraint!
    @IBOutlet weak var cns_signInTop: NSLayoutConstraint!
    @IBOutlet weak var cns_txtLeft: NSLayoutConstraint!
    @IBOutlet weak var lblErrorMessage: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    override func viewDidLoad()
    {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_LogoWidth.constant = (50*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = 70
            self.cns_iconHeight.constant = 35
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 10
            self.cns_logoBottom.constant = 100
            self.cns_signInTop.constant = 90
            self.cns_txtLeft.constant = 14
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_LogoWidth.constant = (64*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_iconHeight.constant = (20*self.cns_txtHeight.constant)/40
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 8
        }
        
        self.vw_txtEmailContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        self.vw_txtPsdContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        self.btnSignIn.layer.cornerRadius = self.cns_txtHeight.constant/2

        self.txtEmailId.attributedPlaceholder = NSAttributedString(string: "Email",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
        self.txtPassword.attributedPlaceholder = NSAttributedString(string: "●●●●●●●●●",
                                                                    attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
    }
    
    @IBAction func btnSignUp_Clicked(_ sender: Any)
    {
        let signUpVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SignUpVC")
        self.navigationController?.pushViewController(signUpVC, animated: false)
        self.clearAllData()
    }
    
    @IBAction func btnSignIn_Clicked(_ sender: Any)
    {
        self.view.endEditing(true)
        if(self.txtEmailId.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please enter EmailId.")
            self.lblErrorMessage.text = "Please enter Email ID."
        }
        else if(!self.txtEmailId.isValidEmail())
        {
            //self.showMessageAlert(message: "Please enter valid EmailId.")
            self.lblErrorMessage.text = "Please enter valid Email ID."
        }
        else if(self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please enter Password.")
            self.lblErrorMessage.text = "Please enter Password."
        }
        else
        {
            
//            var arPrjs = [clsProjectLocalDB]()
//            DbOperations.shared.selectProjectsList(completionHandler: { (isSuccess, response)
//                in
//                if isSuccess && response.count > 0
//                {
//                    arPrjs = response
//                    print("ar result is \(arPrjs)")
//                }
//            })
            
            
//            let formatter = DateFormatter()
//            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
//            let currentDate = formatter.string(from: Date()) // string purpose I add here
            
//            let prj = clsProjectLocalDB(fromJson: [:])
//            prj.ProjectId = 2
//            prj.ProjectName = "test 2"
//            prj.ProjectStatus = "Active"
//            prj.IsFlagged = 0
//            prj.DueDateAndTime = currentDate
//            prj.EstimatedDuration = 50
//            prj.EstimatedDurationIn = 2
//            prj.ProjectType = "Parellel"
//            prj.ProjectNotes = ""
//            prj.CreatedByUserId = 1
//            prj.CreatedOnDateTime = currentDate
//            prj.IsUploadedOnServer = 0
//
//            _ = DbOperations.shared.insertProjectData(objProject: prj)
//
//
//            let prjMember = clsProjectMembers()
//            prjMember.ProjectId = 1
//            prjMember.MemberUserId = 1
//            prjMember.MemberEmailId = "abc@pqr.com"
//            prjMember.HasCreatedProject = 1
//            prjMember.IsUploadedOnServer = 0
//
//            _ = DbOperations.shared.insertProjectMemberData(objProjectMember: prjMember)
//
//            let tsk = clsTask()
//            tsk.TaskId = 2
//            tsk.TaskName = "test Task"
//            tsk.ProjectId = 2
//            tsk.IsFlagged = 1
//            tsk.DueDateAndTime = currentDate
//            tsk.EstimatedDuration = 10
//            tsk.EstimatedDurationIn = 1
//            tsk.TaskNotes = "first sample task"
//            tsk.CreatedByUserId = 1
//            tsk.CreatedOnDateTime = currentDate
//            tsk.AssignedToUserId = 1
//            tsk.AssignedOnDateTime = currentDate
//            tsk.IsTaskCompleted = 0
//            tsk.CompletedOnDateTime = currentDate
//            tsk.IsUploadedOnServer = 0
//
//            _ = DbOperations.shared.insertTaskData(objTask: tsk)
            
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallLoginService()
            
       
        }
    }
    
    func CallLoginService()
    {
        var Tzone = CommonUtility.shared.getUserTimeZone()
        if(Tzone == "")
        {
            Tzone = TimeZone.current.identifier
        }
        let params : [String : Any] = [LoginParam.keyEmailId : self.txtEmailId.text!, LoginParam.keyPassword : self.txtPassword.text!, SetUserTokenKey.keyDeviceToken : AppDelegate.sharedDelegate().deviceToken, LoginParam.keyType : "\(constTypeiOS)", LoginParam.keyDeviceType : "\(currentDeviceType)", LoginParam.keyTimeZone : Tzone]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.login_api, parameters: params) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                    AppDelegate.sharedDelegate().UserId = response.result[MainResponseCodeConstant.keyUserId].stringValue
                    CommonUtility.shared.setUserId(str: AppDelegate.sharedDelegate().UserId)
                    AppDelegate.sharedDelegate().UserEmail = response.result[MainResponseCodeConstant.keyUserEmail].stringValue
                    CommonUtility.shared.setUserEmail(str: AppDelegate.sharedDelegate().UserEmail)
                    CommonUtility.shared.setUserTimeZone(str: response.result[MainResponseCodeConstant.keyUserTimeZone].stringValue)
                    
                    AppDelegate.sharedDelegate().setAppRoot()
                    self.clearAllData()

                    if(response.result[MainResponseCodeConstant.keyAuthenticationToken].exists())
                    {
                        CommonUtility.shared.setAPIToken(str: response.result[MainResponseCodeConstant.keyAuthenticationToken].stringValue)
                    }
                }
                else if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeThree)
                {
                    let vc : EnterVCodeVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "EnterVCodeVC") as! EnterVCodeVC
                    vc.emailId = self.txtEmailId.text!
                    self.navigationController?.pushViewController(vc, animated: false)
                    self.clearAllData()
                }
                else
                {
                    //self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    self.lblErrorMessage.text = response.result[MainResponseCodeConstant.keyResponseText].stringValue
                }
            }
            else
            {
                //self.showMessageAlert(message: response.error!.localizedDescription)
                self.lblErrorMessage.text = response.error!.localizedDescription
            }
        }
    }
    
    @IBAction func btnForgotPassword_Clicked(_ sender: Any)
    {
        let FpswdVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "ForgotPasswordVC")
        self.navigationController?.pushViewController(FpswdVC, animated: false)
        self.clearAllData()
    }
    
    func clearAllData()
    {
        //self.txtEmailId.text = ""
        //self.txtPassword.text = ""
        self.view.endEditing(true)
       // self.lblErrorMessage.text = ""
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
