//
//  ChangePasswordVC.swift
//  iTask
//
//  Created by Intelli on 2019-10-03.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class ChangePasswordVC: UIViewController {

    
    @IBOutlet weak var txtConfirmPassword: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var vw_txtPsdContainer: UIView!
    @IBOutlet weak var vw_txtConfPsdContainer: UIView!
    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_txtHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_iconLeft: NSLayoutConstraint!
    @IBOutlet weak var cns_backWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_txtLeft: NSLayoutConstraint!
    @IBOutlet weak var cns_createAccHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_createBtmHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_txtContainerTop: NSLayoutConstraint!
    @IBOutlet weak var cns_goTop: NSLayoutConstraint!
    @IBOutlet weak var lblErrorMessage: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var emailId : String = ""
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = 70
            self.cns_iconHeight.constant = 35
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 10
            self.cns_backWidth.constant = 22
            self.cns_goWidth.constant = 84
            self.cns_txtLeft.constant = 14
            self.cns_createAccHeight.constant = 60
            self.cns_createBtmHeight.constant = 4
            self.cns_txtContainerTop.constant = 60
            //self.cns_goTop.constant = 60
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_iconHeight.constant = (20*self.cns_txtHeight.constant)/40
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 8
            self.cns_goWidth.constant = (44*UIScreen.main.bounds.size.width)/320
        }
        
        self.vw_txtPsdContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        self.vw_txtConfPsdContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        
        self.txtPassword.attributedPlaceholder = NSAttributedString(string: "Password",
                                                                    attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
        self.txtConfirmPassword.attributedPlaceholder = NSAttributedString(string: "Confirm Password",
                                                                           attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
        // Do any additional setup after loading the view.
    }
    
    @IBAction func btnSubmit_Clicked(_ sender: Any)
    {
        self.view.endEditing(true)
        if(self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please enter Password.")
            self.lblErrorMessage.text = "Please enter Password."
        }
        else if((self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)! < 6)// || (self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)! > 16)
        {
            self.lblErrorMessage.text = "Please enter Password with minimum 6 characters."
        }
        else if(self.txtConfirmPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count == 0)
        {
            //self.showMessageAlert(message: "Please retype Password.")
            self.lblErrorMessage.text = "Please confirm Password."
        }
            //        else if((self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)! < 8 || (self.txtPassword.text?.trimmingCharacters(in: .whitespacesAndNewlines).count)! > 16)
            //        {
            //            self.showMessageAlert(message: "Please enter Password between 8-16 characters.")
            //        }
        else if(self.txtConfirmPassword.text != self.txtPassword.text)
        {
            //self.showMessageAlert(message: "Password is mismatching.")
            self.lblErrorMessage.text = "Password is mismatching."
        }
        else
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallChangePasswordService()
        }
    }
    
    func CallChangePasswordService()
    {
        var Tzone = CommonUtility.shared.getUserTimeZone()
        if(Tzone == "")
        {
            Tzone = TimeZone.current.identifier
        }
        let params : [String : Any] = [ChangePasswordParam.keyEmailId : self.emailId, ChangePasswordParam.keyPassword : self.txtPassword.text!, SetUserTokenKey.keyDeviceToken : AppDelegate.sharedDelegate().deviceToken, ChangePasswordParam.keyTimeZone : Tzone]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.change_password_api, parameters: params) { (response) in
            
            self.view.isUserInteractionEnabled =  true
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
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    
    func clearAllData()
    {
        self.txtPassword.text = ""
        self.txtConfirmPassword.text = ""
        self.view.endEditing(true)
        self.lblErrorMessage.text = ""
    }
    

}
