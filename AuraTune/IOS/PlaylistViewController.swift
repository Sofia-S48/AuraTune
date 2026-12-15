import UIKit
import AVFoundation

// This view controller displays the personalized music recommendations.
// It requests the final playlist from the ViewModel, displays the songs
// in a UITableView, allows users to listen to previews, and provides
// the option to create a playlist in Spotify.


class PlaylistViewController: UIViewController {
// IBOutlet connections to the playlist title, song table,
// Spotify creation button, and error message label.

// AVPlayer is used to play the song previews retrieved from Deezer.

// Stores the index path of the song currently being played.

// Stores the notification observer used to detect when a song preview ends.

// Holds the image captured during the mood detection stage.

// Shared ViewModel containing the user's weather, mood, transcript,
// generated recommendations, and matching Deezer songs.

// Array containing the songs currently displayed in the table view.

// Service responsible for communicating with the Spotify Web API.

    // Storyboard outlets for the playlist heading, song list, Spotify action, and error feedback.
    // Storyboard outlets for the playlist heading, song list, Spotify action, and error feedback.
    @IBOutlet weak var playlistTitleLabel: UILabel!
    @IBOutlet weak var songTableView: UITableView!
    @IBOutlet weak var createSpotifyButton: UIButton!
    
    @IBOutlet weak var errorLabel: UILabel!
    
    // Holds the player for the currently selected Deezer preview, if one is playing.
    // Holds the player for the currently selected Deezer preview, if one is playing.
    private var audioPlayer: AVPlayer?
    // Identifies the table row whose preview is currently active.
    // Identifies the table row whose preview is currently active.
    private var currentPlayingIndexPath: IndexPath?
    // Observes the end of the current preview so its Play button can be reset.
    // Observes the end of the current preview so its Play button can be reset.
    private var playbackObserver: NSObjectProtocol?
    // Image passed from the mood screen; retained for this screen's workflow/UI.
    // Image passed from the mood screen; retained for this screen's workflow/UI.
    var moodImage: UIImage?
    // Shared ViewModel containing the Gemini recommendations and Deezer matches.
    // Shared ViewModel containing the Gemini recommendations and Deezer matches.
    var viewModel: MusicRecommendationViewModel!
    // Local array used as the table view's data source after playlist generation completes.
    // Local array used as the table view's data source after playlist generation completes.
    var songs: [Song] = []
    
    
    // Handles Spotify track matching and playlist creation after authentication succeeds.
    // Handles Spotify track matching and playlist creation after authentication succeeds.
    private let spotifyService = SpotifyService()

// Called when the playlist results screen loads.
// Configures the table view's data source and delegate,
// sets the row height, hides the error label, and starts
// generating the personalized playlist.
    override func viewDidLoad() {
        super.viewDidLoad()

        print("Playlist Results screen loaded!")

        songTableView.dataSource = self
        songTableView.delegate = self
        songTableView.rowHeight = 90
        
        errorLabel.isHidden = true

        generatePlaylist()
    }
// Requests playlist generation from the ViewModel.
// Once the asynchronous operation finishes, retrieves the matching
// Deezer songs, refreshes the table view, and displays an error
// message if the playlist could not be generated.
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
// Searches the application's backend Deezer endpoint using a song query.
// The response is decoded into DeezerSearchResponse and the resulting
// tracks are displayed in the table view.
// This is a separate search helper from the ViewModel workflow.
    // Retained helper for directly loading a Deezer search; the displayed playlist is currently
    // populated through viewModel.generatePlaylist() in generatePlaylist().
    // Retained helper for directly loading a Deezer search; the displayed playlist is currently
    // populated through viewModel.generatePlaylist() in generatePlaylist().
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
// Tells the table view how many rows it should display.
// Each row represents one song in the songs array.
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return songs.count
    }
// Creates and configures each song cell in the table view.
// Displays the song title, artist, preview URL, and album cover.
// The play button receives a closure that calls togglePreview()
// for the corresponding song.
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
// Controls playback of the selected song preview.
// If the selected song is already playing, playback is paused.
// Otherwise, the previous preview is stopped and the new preview starts.
// An observer is also registered to reset the play button when
// the current preview finishes.
    // Deezer preview URLs are optional, so playback is skipped when a track has no valid preview.
    // Deezer preview URLs are optional, so playback is skipped when a track has no valid preview.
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

// Handles the user's request to create a Spotify playlist.
// First checks that songs are available, then starts Spotify
// authentication. If authentication succeeds, the SpotifyService
// searches for matching tracks and creates the playlist.
// On success, the user is redirected to the confirmation screen.
// If an error occurs, the error message is displayed and the
// button is re-enabled.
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
    
 // Prepares navigation to the Spotify success screen.
// Passes the URL of the newly created Spotify playlist so that
// the destination screen can display or open the playlist.   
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
