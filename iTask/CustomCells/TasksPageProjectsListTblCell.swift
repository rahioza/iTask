//
//  TasksListTblCell.swift
//  iTask
//
//  Created by Intelli on 2019-11-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class TasksPageProjectsListTblCell: UITableViewCell {

    @IBOutlet weak var lblTaskTitle: UILabel!
    @IBOutlet weak var lblTaskDate: UILabel!
    @IBOutlet weak var btnSelection: UIButton!
    @IBOutlet weak var btnProjectIcon: UIButton!
    @IBOutlet weak var btn_comment_icon: UIButton!
    @IBOutlet weak var btn_attachment_icon: UIButton!
    @IBOutlet weak var img_flag: UIButton!
    @IBOutlet weak var cns_options_bar_height: NSLayoutConstraint!
    @IBOutlet weak var cns_option_icon_height: NSLayoutConstraint!
    @IBOutlet weak var btn_schedule: UIButton!
    @IBOutlet weak var btn_comment: UIButton!
    @IBOutlet weak var btn_edit: UIButton!
    @IBOutlet weak var btn_reminder: UIButton!
    @IBOutlet weak var cns_date_right_margin: NSLayoutConstraint!
    @IBOutlet weak var lblFirstTagName: UIButton!
    @IBOutlet weak var lblPlusTagCount: UIButton!
    @IBOutlet weak var btnRepeatIcon: UIButton!
    
    @IBOutlet weak var vw_projectColor: UIView!
    @IBOutlet weak var lblProjectTitle: UILabel!
    @IBOutlet weak var cns_projectDetails_height: NSLayoutConstraint!
    @IBOutlet weak var cns_projectDetails_top_padding: NSLayoutConstraint!
    @IBOutlet weak var cns_FirstTagWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_commentWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_attachmentWidth: NSLayoutConstraint!
    @IBOutlet weak var cns_FirstTagHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_ImgReviewHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_ImgReviewLeft: NSLayoutConstraint!
    @IBOutlet weak var img_ProjectStatus: UIImageView!
    @IBOutlet weak var cns_Select_icon_left: NSLayoutConstraint!
    @IBOutlet weak var btnRightArrow: UIButton!
    @IBOutlet weak var btnDownArrow: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.cns_commentWidth.constant = (UIDevice.current.userInterfaceIdiom == .pad) ? 44 : 36
        self.cns_attachmentWidth.constant = (UIDevice.current.userInterfaceIdiom == .pad) ? 43 : 35
        self.cns_FirstTagHeight.constant = (UIDevice.current.userInterfaceIdiom == .pad) ? 20 : 18
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
