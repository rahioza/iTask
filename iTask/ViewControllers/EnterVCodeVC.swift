//
//  EnterVCodeVC.swift
//  iTask
//
//  Created by Intelli on 2019-09-27.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class EnterVCodeVC: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var cns_leftToView: NSLayoutConstraint!
    @IBOutlet weak var cns_backWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_goTop: NSLayoutConstraint!
    @IBOutlet weak var cns_createAccHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_createBtmHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_codeViewWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_codeViewHeight: NSLayoutConstraint!
    @IBOutlet weak var vw_Number1: UIView!
    @IBOutlet weak var txtNumber4: UITextField!
    @IBOutlet weak var txtNumber3: UITextField!
    @IBOutlet weak var txtNumber2: UITextField!
    @IBOutlet weak var txtNumber1: UITextField!
    @IBOutlet weak var vw_Number4: UIView!
    @IBOutlet weak var vw_Number3: UIView!
    @IBOutlet weak var vw_Number2: UIView!
    @IBOutlet weak var cns_txtMargin: NSLayoutConstraint!
    @IBOutlet weak var lblErrorMessage: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    
    var emailId : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        if(UIDevice.current.userInterfaceIdiom == .pad)
        {
            self.cns_leftToView.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_backWidth.constant = 22
            self.cns_goWidth.constant = 84
            self.cns_createAccHeight.constant = 60
            self.cns_createBtmHeight.constant = 4
            self.cns_codeViewHeight.constant = 90
            self.cns_codeViewWidth.constant = (self.cns_codeViewHeight.constant * 4) + 30
            
            self.vw_Number1.layer.cornerRadius = 9.0
            self.vw_Number2.layer.cornerRadius = 9.0
            self.vw_Number3.layer.cornerRadius = 9.0
            self.vw_Number4.layer.cornerRadius = 9.0
            self.txtNumber1.layer.cornerRadius = 9.0
            self.txtNumber2.layer.cornerRadius = 9.0
            self.txtNumber3.layer.cornerRadius = 9.0
            self.txtNumber4.layer.cornerRadius = 9.0
            
            self.cns_txtMargin.constant = -6
            
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_goWidth.constant = (44*UIScreen.main.bounds.size.width)/320
        }

        // Do any additional setup after loading the view.
    }
    
    func clearAllData()
    {
        self.txtNumber1.text = ""
        self.txtNumber2.text = ""
        self.txtNumber3.text = ""
        self.txtNumber4.text = ""
        self.view.endEditing(true)
        self.lblErrorMessage.text = ""
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    

    @IBAction func btnResendCode_Clicked(_ sender: Any)
    {
         self.view.isUserInteractionEnabled = false
         self.act_indicator.startAnimating()
         self.CallResendCodeService()
    }
    
    @IBAction func btnVerificationCodeEntered(_ sender: Any)
    {
        self.view.endEditing(true)
        if(self.txtNumber1.text!.count == 1 && self.txtNumber2.text!.count == 1 && self.txtNumber3.text!.count == 1 && self.txtNumber4.text!.count == 1)
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallVerificationCodeService()
        }
        else
        {
            //self.showMessageAlert(message: "Please enter Verification Code.")
            self.lblErrorMessage.text = "Please enter Verification Code."
        }
    }
    
    func CallVerificationCodeService()
    {
        var Tzone = CommonUtility.shared.getUserTimeZone()
        if(Tzone == "")
        {
            Tzone = TimeZone.current.identifier
        }
        
        let params : [String : Any] = [VerifyCodeParam.keyEmailId : self.emailId, VerifyCodeParam.keyVerificationCode : self.txtNumber1.text! + self.txtNumber2.text! + self.txtNumber3.text! + self.txtNumber4.text!, SetUserTokenKey.keyDeviceToken : AppDelegate.sharedDelegate().deviceToken, VerifyCodeParam.keyTimeZone : Tzone]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.verify_code_api, parameters: params) { (response) in
            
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
                    if(response.result[MainResponseCodeConstant.keyAuthenticationToken].exists())
                    {
                        CommonUtility.shared.setAPIToken(str: response.result[MainResponseCodeConstant.keyAuthenticationToken].stringValue)
                    }
                    self.clearAllData()
                    let SuccessVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SignUpSuccessVC")
                    self.navigationController?.pushViewController(SuccessVC, animated: false)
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
    
    func CallResendCodeService()
    {
        let params : [String : Any] = [ResendCodeParam.keyEmailId : self.emailId]
        
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.resend_code_api, parameters: params) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
//                    let DBVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "SignUpSuccessVC")
//                    self.navigationController?.pushViewController(DBVC, animated: false)
                      //self.showMessageAlert(message: response.result[MainResponseCodeConstant.keyResponseText].stringValue)
                    self.lblErrorMessage.text =  response.result[MainResponseCodeConstant.keyResponseText].stringValue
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
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let maxLength = 1
        let currentString: NSString = textField.text! as NSString
        let newString: NSString =
            currentString.replacingCharacters(in: range, with: string) as NSString
    
        
        
        if(newString.length == maxLength)
        {
            self.perform(#selector(moveToNextTxtFld), with: textField.tag, afterDelay: 0.1)
        }
    
        return newString.length <= maxLength
    }
    
    @objc func moveToNextTxtFld(_ tg : NSNumber)
    {
        if let txtField1 = self.view.viewWithTag(Int(truncating: tg) + 1) as? UITextField {
            txtField1.becomeFirstResponder()
        }
    }

}
