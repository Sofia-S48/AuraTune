import UIKit

class SongTableViewCell: UITableViewCell {

    @IBOutlet weak var albumImageView: UIImageView!
    @IBOutlet weak var songTitleLabel: UILabel!
    @IBOutlet weak var artistNameLabel: UILabel!
    @IBOutlet weak var playButton: UIButton!

    var previewURL: String?
    var onPlayTapped: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func playButtonTapped(_ sender: UIButton) {
        onPlayTapped?()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onPlayTapped = nil
        previewURL = nil
        playButton.setTitle("Play", for: .normal)
    }
    func setPlayButtonTitle(_ title: String) {
        playButton.setTitle(title, for: .normal)
    }
}
