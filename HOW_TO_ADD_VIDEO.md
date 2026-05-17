# 🎥 How to Add Your Demo Video

## 📍 Current Status

Your video file `FinAI.mp4` needs to be moved to the `demos/` folder.

---

## 🚀 Quick Steps

### Step 1: Move Video to Demos Folder

```powershell
# Windows PowerShell
Move-Item -Path "FinAI.mp4" -Destination "demos/FinAI.mp4"
```

```bash
# Linux/Mac
mv FinAI.mp4 demos/FinAI.mp4
```

### Step 2: Update .gitignore (if video is large)

If your video is **larger than 100MB**, you should NOT commit it to Git. Instead:

**Option A: Use Git LFS (Large File Storage)**

```bash
# Install Git LFS
git lfs install

# Track MP4 files
git lfs track "*.mp4"

# Add .gitattributes
git add .gitattributes

# Now add your video
git add demos/FinAI.mp4
git commit -m "docs: add demo video"
```

**Option B: Host Externally (Recommended)**

Upload to:
- **YouTube** (Public or Unlisted)
- **Loom** (Free screen recording hosting)
- **Google Drive** (Public link)
- **Vimeo**

Then update README.md with the link.

---

## 📝 Update README with Video Link

### Option 1: GitHub Hosted (if < 100MB)

After moving video to `demos/` folder:

```markdown
## 🎥 Demo Video

**Watch the complete system walkthrough:**

![Demo Video](demos/FinAI.mp4)

Or download: [FinAI Demo Video](demos/FinAI.mp4)
```

### Option 2: YouTube Hosted (Recommended)

1. Upload video to YouTube
2. Get the video ID from URL: `https://www.youtube.com/watch?v=VIDEO_ID`
3. Update README.md:

```markdown
## 🎥 Demo Video

**Watch the complete system walkthrough:**

[![FinAI Demo Video](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)

*Click the image above to watch the demo on YouTube*
```

### Option 3: Embedded YouTube Video

```markdown
## 🎥 Demo Video

<div align="center">
  <a href="https://www.youtube.com/watch?v=VIDEO_ID">
    <img src="https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg" alt="FinAI Demo" width="600">
  </a>
  <p><i>Click to watch the full demo on YouTube</i></p>
</div>
```

### Option 4: Loom Video

1. Upload to Loom.com
2. Get shareable link
3. Update README.md:

```markdown
## 🎥 Demo Video

**Watch the complete system walkthrough:**

🎬 [Watch Demo on Loom](https://www.loom.com/share/YOUR_VIDEO_ID)
```

### Option 5: Google Drive

1. Upload to Google Drive
2. Right-click → Share → Get link → Anyone with link can view
3. Update README.md:

```markdown
## 🎥 Demo Video

**Watch the complete system walkthrough:**

📹 [Download Demo Video (Google Drive)](https://drive.google.com/file/d/YOUR_FILE_ID/view)
```

---

## 🎬 Video Hosting Comparison

| Platform | Pros | Cons | Best For |
|----------|------|------|----------|
| **YouTube** | Free, unlimited, good quality, embeddable | Public (or unlisted) | Portfolio projects |
| **Loom** | Easy, quick, free tier, good for demos | 5-min limit on free | Quick demos |
| **Google Drive** | Easy, private control | Download required | Private sharing |
| **Git LFS** | In repository | 1GB free limit, complex | Small videos |
| **Vimeo** | Professional, high quality | Limited free tier | Professional portfolio |

---

## 📋 Recommended Approach

### For Your Portfolio (Best Option):

1. **Upload to YouTube** (Unlisted if you want privacy)
   - Go to YouTube.com
   - Click "Create" → "Upload video"
   - Upload `FinAI.mp4`
   - Set visibility to "Unlisted" (only people with link can view)
   - Copy video URL

2. **Update README.md**:

```markdown
## 🎥 Demo Video

**Watch the complete system walkthrough:**

[![FinAI Demo Video](https://img.youtube.com/vi/YOUR_VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=YOUR_VIDEO_ID)

*Click the image above to watch the full demo (5 minutes)*

**What's shown in the demo:**
- ✅ Live transaction monitoring dashboard
- ✅ Real-time fraud scoring (3-layer system)
- ✅ Multi-agent AI investigation in action
- ✅ Risk metrics and detailed analysis
- ✅ Human-in-the-loop decision workflow
- ✅ Complete audit trail review
```

3. **Keep local copy in demos/ folder** (but don't commit if large):

Add to `.gitignore`:
```
# Demo videos (large files)
demos/*.mp4
demos/*.mov
demos/*.avi
```

---

## 🎯 Current README Section

I've already added a demo section to your README.md. You just need to:

1. **Move video**: `Move-Item FinAI.mp4 demos/`
2. **Upload to YouTube** (recommended)
3. **Update README.md** with your YouTube video ID

Replace this line in README.md:
```markdown
https://github.com/YOUR_USERNAME/finai-fraud-detection/assets/YOUR_USER_ID/FinAI.mp4
```

With:
```markdown
[![FinAI Demo](https://img.youtube.com/vi/YOUR_VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=YOUR_VIDEO_ID)
```

---

## 🔍 Find Your Video

If you can't find `FinAI.mp4`, search for it:

```powershell
# Windows PowerShell
Get-ChildItem -Path . -Filter "FinAI.mp4" -Recurse -ErrorAction SilentlyContinue

# Or search for any video files
Get-ChildItem -Path . -Include *.mp4,*.mov,*.avi -Recurse -ErrorAction SilentlyContinue
```

```bash
# Linux/Mac
find . -name "FinAI.mp4"

# Or search for any video files
find . -type f \( -name "*.mp4" -o -name "*.mov" -o -name "*.avi" \)
```

---

## ✅ Final Checklist

- [ ] Find FinAI.mp4 file
- [ ] Move to `demos/` folder
- [ ] Upload to YouTube (recommended)
- [ ] Update README.md with video link
- [ ] Test the link works
- [ ] Commit changes to Git

---

## 💡 Pro Tips

1. **Add a thumbnail**: Take a screenshot of your app and use it as thumbnail
2. **Add timestamps**: In video description, add timestamps for key features
3. **Keep it short**: 3-5 minutes is ideal for demos
4. **Add captions**: YouTube auto-generates them
5. **Professional title**: "FinAI - Real-Time Fraud Detection System Demo"

---

## 📞 Need Help?

If you're stuck, just:
1. Upload video to YouTube
2. Copy the video URL
3. Replace `YOUR_VIDEO_ID` in README.md with your actual video ID

**Example:**
- YouTube URL: `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
- Video ID: `dQw4w9WgXcQ`

---

**🎬 Your demo video will make your project stand out even more!**
