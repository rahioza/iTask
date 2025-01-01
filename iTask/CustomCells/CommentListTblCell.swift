//
//  CommentListTblCell.swift
//  iTask
//
//  Created by Intelli on 2020-01-03.
//  Copyright © 2020 Intelli. All rights reserved.
//

import UIKit
import PaddingLabel

class CommentListTblCell: UITableViewCell {

    @IBOutlet weak var lblCommentorName: UILabel!
    @IBOutlet weak var lblCommentDate: UILabel!
    @IBOutlet weak var lblCommentText: PaddingLabel!
    @IBOutlet weak var imgComment: UIImageView!
    @IBOutlet weak var btnReply: UIButton!
    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var cns_date_width: NSLayoutConstraint!
    @IBOutlet weak var cns_img_width: NSLayoutConstraint!
    @IBOutlet weak var cns_img_height: NSLayoutConstraint!
    @IBOutlet weak var cns_name_leading: NSLayoutConstraint!
    var LongPressGesture: UILongPressGestureRecognizer!
    var TapGesture: UITapGestureRecognizer!
    @IBOutlet weak var cns_btnReplyHeight: NSLayoutConstraint!
    @IBOutlet weak var cns_icon_height: NSLayoutConstraint!
    @IBOutlet weak var cns_title_height: NSLayoutConstraint!
    @IBOutlet weak var cns_title_bottom_margin: NSLayoutConstraint!
    @IBOutlet weak var cns_title_left_margin: NSLayoutConstraint!
    @IBOutlet weak var lblProjectTaskTitle: UILabel!
        
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.LongPressGesture = UILongPressGestureRecognizer()
        self.TapGesture = UITapGestureRecognizer()
        self.TapGesture.numberOfTapsRequired = 1
        self.addGestureRecognizer(self.LongPressGesture)
        self.imgComment.addGestureRecognizer(self.TapGesture)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
