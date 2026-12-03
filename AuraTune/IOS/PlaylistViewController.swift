import UIKit
import AVFoundation

class PlaylistViewController: UIViewController {

    @IBOutlet weak var playlistTitleLabel: UILabel!
    @IBOutlet weak var songTableView: UITableView!
    @IBOutlet weak var createSpotifyButton: UIButton!
    
    private var audioPlayer: AVPlayer?
    private var currentPlayingIndexPath: IndexPath?
    private var playbackObserver: NSObjectProtocol?
    var moodImage: UIImage?
    
    
    var songs: [Song] = [
        Song(
            deezerID: 3128096,
            title: "Yellow",
            artist: "Coldplay",
            albumCoverURL: "",
            previewURL: nil
        ),
        Song(
            deezerID: 3135556,
            title: "Viva La Vida",
            artist: "Coldplay",
            albumCoverURL: "",
            previewURL: nil
        ),
        Song(
            deezerID: 3135557,
            title: "Fix You",
            artist: "Coldplay",
            albumCoverURL: "",
            previewURL: nil
        )
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        print("Playlist Results screen loaded!")

        songTableView.dataSource = self
        songTableView.delegate = self

        songTableView.rowHeight = 90
    }
}

extension PlaylistViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return songs.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "SongCell",
            for: indexPath
        ) as! SongTableViewCell
        
        cell.albumImageView.image = nil
        
        let song = songs[indexPath.row]

        cell.songTitleLabel.text = song.title
        cell.artistNameLabel.text = song.artist
        cell.previewURL = song.previewURL
        
        if let imageURL = URL(string: song.albumCoverURL),
           !song.albumCoverURL.isEmpty {

            URLSession.shared.dataTask(with: imageURL) { data, _, _ in
                guard let data = data,
                      let image = UIImage(data: data) else {
                    return
                }

                DispatchQueue.main.async {
                    if tableView.indexPath(for: cell) == indexPath {
                        cell.albumImageView.image = image
                    }
                }
            }.resume()
        }

        return cell
    }
    private func togglePreview(for song: Song, at indexPath: IndexPath) {

        guard let previewURL = song.previewURL,
              let url = URL(string: previewURL) else {
            return
        }

        // Pause if this is the song already playing
        if currentPlayingIndexPath == indexPath,
           audioPlayer?.timeControlStatus == .playing {

            audioPlayer?.pause()

            (songTableView.cellForRow(at: indexPath) as? SongTableViewCell)?
                .setPlayButtonTitle("Play")

            return
        }

        // Stop the previous song
        if let previousIndex = currentPlayingIndexPath {

            (songTableView.cellForRow(at: previousIndex) as? SongTableViewCell)?
                .setPlayButtonTitle("Play")
        }

        // Remove the previous playback observer
        if let observer = playbackObserver {
            NotificationCenter.default.removeObserver(observer)
            playbackObserver = nil
        }

        // Start the new song
        let playerItem = AVPlayerItem(url: url)
        audioPlayer = AVPlayer(playerItem: playerItem)
        currentPlayingIndexPath = indexPath

        audioPlayer?.play()

        (songTableView.cellForRow(at: indexPath) as? SongTableViewCell)?
            .setPlayButtonTitle("Pause")

        // Reset the button when the preview finishes
        playbackObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in

            guard let self = self else { return }

            (self.songTableView.cellForRow(at: indexPath) as? SongTableViewCell)?
                .setPlayButtonTitle("Play")

            self.audioPlayer = nil
            self.currentPlayingIndexPath = nil
        }
    }
}
