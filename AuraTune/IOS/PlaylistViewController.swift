import UIKit
import AVFoundation




class PlaylistViewController: UIViewController {

    @IBOutlet weak var playlistTitleLabel: UILabel!
    @IBOutlet weak var songTableView: UITableView!
    @IBOutlet weak var createSpotifyButton: UIButton!
    
    @IBOutlet weak var errorLabel: UILabel!
    
    private var audioPlayer: AVPlayer?
    private var currentPlayingIndexPath: IndexPath?
    private var playbackObserver: NSObjectProtocol?
    var moodImage: UIImage?
    var viewModel: MusicRecommendationViewModel!
    var songs: [Song] = []
    
    
    private let spotifyService = SpotifyService()

    
    override func viewDidLoad() {
        super.viewDidLoad()

        print("Playlist Results screen loaded!")

        songTableView.dataSource = self
        songTableView.delegate = self
        songTableView.rowHeight = 90
        
        errorLabel.isHidden = true

        generatePlaylist()
    }

    private func generatePlaylist() {

        Task {
            await viewModel.generatePlaylist()

            songs = viewModel.deezerSongs

            songTableView.reloadData()

            if let error = viewModel.errorMessage {
                errorLabel.text = error
                errorLabel.isHidden = false
            } else {
                errorLabel.isHidden = true
            }
        }
    }

    
    private let baseURL = "http://127.0.0.1:8000"

    private func fetchSongs(query: String) {
        guard let encodedQuery = query.addingPercentEncoding(
            withAllowedCharacters: .urlQueryAllowed
        ),
        let url = URL(string: "\(baseURL)/deezer/search?query=\(encodedQuery)&limit=10")
        else {
            print("Invalid API URL")
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in

            if let error = error {
                print("API Error:", error.localizedDescription)
                return
            }

            guard let data = data else {
                print("No data received")
                return
            }

            do {
                let result = try JSONDecoder().decode(
                    DeezerSearchResponse.self,
                    from: data
                )

                DispatchQueue.main.async {
                    self?.songs = result.tracks
                    self?.songTableView.reloadData()
                    print("Loaded \(result.tracks.count) songs")
                }

            } catch {
                print("JSON decoding error:", error)
            }

        }.resume()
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
        
        cell.onPlayTapped = { [weak self] in
            self?.togglePreview(for: song, at: indexPath)
        }
        
        if let albumCoverURL = song.albumCoverURL,
           !albumCoverURL.isEmpty,
           let imageURL = URL(string: albumCoverURL) {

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
    
    @IBAction func createSpotifyPlaylistTapped(_ sender: UIButton) {

        guard !songs.isEmpty else {
            errorLabel.text = "No songs available to add."
            errorLabel.isHidden = false
            return
        }

        createSpotifyButton.isEnabled = false
        createSpotifyButton.setTitle("Connecting...", for: .normal)

        SpotifyAuthManager.shared.login { [weak self] result in

            guard let self = self else { return }

            switch result {

            case .success(let accessToken):

                Task {
                    do {
                        let playlistURL = try await self.spotifyService.createPlaylist(
                            songs: self.songs,
                            accessToken: accessToken
                        )

                        await MainActor.run {
                            self.createSpotifyButton.isEnabled = true
                            self.createSpotifyButton.setTitle(
                                "Create Spotify Playlist",
                                for: .normal
                            )

                            self.performSegue(
                                withIdentifier: "showSpotifySuccess",
                                sender: playlistURL
                            )
                        }

                    } catch {
                        await MainActor.run {
                            self.errorLabel.text = error.localizedDescription
                            self.errorLabel.isHidden = false
                            self.createSpotifyButton.isEnabled = true
                            self.createSpotifyButton.setTitle(
                                "Create Spotify Playlist",
                                for: .normal
                            )
                        }
                    }
                }

            case .failure(let error):

                self.errorLabel.text = error.localizedDescription
                self.errorLabel.isHidden = false
                self.createSpotifyButton.isEnabled = true
                self.createSpotifyButton.setTitle(
                    "Create Spotify Playlist",
                    for: .normal
                )
            }
        }
    }
    
    
    override func prepare(
        for segue: UIStoryboardSegue,
        sender: Any?
    ) {
        if segue.identifier == "showSpotifySuccess",
           let destination = segue.destination as? SpotifySuccessViewController,
           let playlistURL = sender as? URL {

            destination.spotifyPlaylistURL = playlistURL
        }
    }
    
    
}
