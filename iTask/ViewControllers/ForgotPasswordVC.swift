//
//  ForgotPasswordVC.swift
//  iTask
//
//  Created by Intelli on 2019-10-03.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class ForgotPasswordVC: UIViewController {
    
    @IBOutlet weak var txtEmailId: UITextField!
    @IBOutlet weak var vw_txtEmailContainer: UIView!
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

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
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
            self.cns_goTop.constant = 60
        }
        else
        {
            self.cns_leftToView.constant = (27*UIScreen.main.bounds.size.width)/320
            self.cns_txtHeight.constant = (35*UIScreen.main.bounds.size.width)/320
            self.cns_iconHeight.constant = (20*self.cns_txtHeight.constant)/40
            self.cns_iconLeft.constant = (self.cns_txtHeight.constant/2) - 8
            self.cns_goWidth.constant = (44*UIScreen.main.bounds.size.width)/320
        }
        
        self.vw_txtEmailContainer.layer.cornerRadius = self.cns_txtHeight.constant/2
        
        self.txtEmailId.attributedPlaceholder = NSAttributedString(string: "Email",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.white,NSAttributedString.Key.font:UIFont(name: "Helvetica", size: (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 15)!])
    }
    
    @IBAction func btnBack_Clicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    
    
    @IBAction func btnSubmit_Clicked(_ sender: Any)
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
        else
        {
            self.view.isUserInteractionEnabled = false
            self.act_indicator.startAnimating()
            self.CallForgotPasswordService()
        }
    }
    
    func CallForgotPasswordService()
    {
        let params : [String : Any] = [ForgotPasswordParam.keyEmailId : self.txtEmailId.text!]
        NetworkUtilities.shared.makePOSTRequest(with: API.baseURL + API.forgot_password_api, parameters: params) { (response) in
            
            self.view.isUserInteractionEnabled = true
            self.act_indicator.stopAnimating()
            if (response.error == nil)
            {
                if(response.result[MainResponseCodeConstant.keyResponseCode].intValue == MainResponseCodeConstant.keyResponseCodeOne)
                {
                   
                    let EOTPVC : EnterOTPVC = StoryBoardConstant.MAIN_STORYBOARD.instantiateViewController(withIdentifier: "EnterOTPVC") as! EnterOTPVC
                    EOTPVC.emailId = self.txtEmailId.text!
                    self.navigationController?.pushViewController(EOTPVC, animated: false)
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
    
    func clearAllData()
    {
        //self.txtEmailId.text = ""
        self.view.endEditing(true)
        //self.lblErrorMessage.text = ""
    }

}
