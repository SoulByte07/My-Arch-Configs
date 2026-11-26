import sys
import json
import re
import urllib.request
from youtube_transcript_api import YouTubeTranscriptApi

def get_video_id(url):
    if "v=" in url:
        return url.split("v=")[1].split("&")[0]
    elif "youtu.be/" in url:
        return url.split("youtu.be/")[1].split("?")[0]
    elif "youtube.com/shorts/" in url:
        return url.split("shorts/")[1].split("?")[0]
    return url

def get_video_title(url):
    try:
        with urllib.request.urlopen(url) as response:
            html = response.read().decode()
            title_match = re.search(r'<title>(.*?)</title>', html)
            if title_match:
                title = title_match.group(1).replace(" - YouTube", "")
                return title
    except Exception:
        pass
    return "Unknown Title"

def fetch_transcript(video_id):
    try:
        # Using the newer instance-based fetch method
        transcript_list = YouTubeTranscriptApi().fetch(video_id)
        return "\n".join([f"[{item.start:.2f}] {item.text}" for item in transcript_list])
    except Exception as e:
        return f"Error fetching transcript: {e}"

def main():
    if len(sys.argv) < 2:
        print(json.dumps({"error": "Usage: python yt_fetcher.py <youtube_url>"}))
        sys.exit(1)
    
    url = sys.argv[1]
    video_id = get_video_id(url)
    title = get_video_title(url)
    transcript = fetch_transcript(video_id)
    
    data = {
        "url": url,
        "video_id": video_id,
        "title": title,
        "transcript": transcript
    }
    
    print(json.dumps(data, indent=2))

if __name__ == "__main__":
    main()
