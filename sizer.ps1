Add-Type -AssemblyName System.Drawing

Function Resize-PngImagesInPlace {
    param (
        [string]$FolderPath,
        [int]$TargetWidth = 430
    )

    if (-not (Test-Path -Path $FolderPath -PathType Container)) {
        Write-Host "Error: Folder '$FolderPath' not found." -ForegroundColor Red
        return
    }

    Write-Host "Processing *.PNG images in: $FolderPath" -ForegroundColor Cyan

    $pngFiles = Get-ChildItem -Path $FolderPath -Filter "*.png" -File

    if ($pngFiles.Count -eq 0) {
        Write-Host "No .png files found in '$FolderPath'." -ForegroundColor Yellow
        return
    }

    foreach ($file in $pngFiles) {
        $filePath = $file.FullName
        Write-Host "Checking: $($file.Name)"

        try {
            $image = [System.Drawing.Image]::FromFile($filePath)
            $currentWidth = $image.Width
            $currentHeight = $image.Height

            if ($currentWidth -ne $TargetWidth) {
                # Calculate new height to maintain aspect ratio
                $newHeight = [int](($TargetWidth / $currentWidth) * $currentHeight)

                Write-Host "  Resizing $($file.Name) from ${currentWidth}x${currentHeight} to ${TargetWidth}x${newHeight}..." -ForegroundColor Yellow

                # Create a new bitmap with the target dimensions
                $resizedImage = New-Object System.Drawing.Bitmap($TargetWidth, $newHeight)

                # Create a Graphics object from the new bitmap
                $graphics = [System.Drawing.Graphics]::FromImage($resizedImage)

                # Set interpolation mode for quality (HighQualityBicubic is good)
                $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

                # Draw the original image onto the new bitmap, scaling it
                $graphics.DrawImage($image, 0, 0, $TargetWidth, $newHeight)

                # Dispose of the Graphics object to free resources
                $graphics.Dispose()

                # Save the resized image, overwriting the original
                # Ensure the original image object is disposed before saving to avoid file lock issues
                $image.Dispose()
                $resizedImage.Save($filePath, [System.Drawing.Imaging.ImageFormat]::Png)

                # Dispose of the resized image object
                $resizedImage.Dispose()

                Write-Host "  Successfully resized $($file.Name)." -ForegroundColor Green
            }
            else {
                Write-Host "  $($file.Name) is already ${TargetWidth}px wide. No action needed." -ForegroundColor DarkGreen
                # Always dispose of the image object when done, even if not resized
                $image.Dispose()
            }
        }
        catch {
            Write-Host "  Error processing $($file.Name): $($_.Exception.Message)" -ForegroundColor Red
            # Attempt to dispose of the image object if it was loaded, in case of error
            if ($image -and $image.GetType().Name -eq "Bitmap") {
                $image.Dispose()
            }
        }
    }

    Write-Host "Image processing complete." -ForegroundColor Cyan
}

<#
## How to Use This Script

1.  **Backup Your Images (Crucial!):** This script will **overwrite your original images**. Before you run it, make a complete backup of the folder containing your PNG files.
2.  **Save the Script:** Copy the PowerShell code above and save it in a file with a `.ps1` extension (e.g., `ResizePngs.ps1`).
3.  **Open PowerShell:** Launch a PowerShell window.
4.  **Set Execution Policy (if needed):** If you've never run PowerShell scripts before, you might need to adjust your execution policy. You can do this by running:
    ```powershell
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
    ```
    Confirm with 'Y' when prompted. This allows local scripts you create to run but still restricts scripts downloaded from the internet.
5.  **Run the Script:**
    * Navigate to the directory where you saved your script using `cd C:\Path\To\Your\Script`.
    * Then, execute the function, **replacing the example path with the actual path to your image folder**:
        ```powershell
        Resize-PngImagesInPlace -FolderPath "C:\Path\To\Your\Images" -TargetWidth 430
        ```
    * You can change `430` to any other desired width if needed.

---

### How This Script Works:

* **`Add-Type -AssemblyName System.Drawing`**: This line loads the necessary .NET assembly that contains image manipulation classes.
* **`[System.Drawing.Image]::FromFile($filePath)`**: This loads your PNG image into memory as a `Bitmap` object.
* **`$image.Width` and `$image.Height`**: These properties give us the current dimensions of the image.
* **`$newHeight = [int](($TargetWidth / $currentWidth) * $currentHeight)`**: This is the crucial calculation to maintain the aspect ratio. It figures out the new height based on the desired width and the original image's proportions.
* **`New-Object System.Drawing.Bitmap($TargetWidth, $newHeight)`**: A new blank image canvas is created with your desired dimensions.
* **`[System.Drawing.Graphics]::FromImage($resizedImage)`**: This creates a `Graphics` object, which is like a drawing surface. We'll use this to draw our original image onto the new blank canvas, scaling it as we go.
* **`$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic`**: This sets the quality of the resizing process. `HighQualityBicubic` generally provides very good results for image scaling.
* **`$graphics.DrawImage($image, 0, 0, $TargetWidth, $newHeight)`**: This command draws the original `$image` onto the `$resizedImage` canvas, fitting it precisely into the new `$TargetWidth` and `$newHeight`.
* **`$image.Dispose()` and `$resizedImage.Dispose()`**: **Very important!** Image objects hold onto file handles. If you don't `Dispose()` of them, PowerShell might not be able to save over the original file because it's still locked. We dispose of the original image *before* saving the new one to prevent this.
* **`$resizedImage.Save($filePath, [System.Drawing.Imaging.ImageFormat]::Png)`**: This saves the newly resized image back to the original file path, overwriting it, and specifies that it should be saved as a PNG.
* **Error Handling (`try { ... } catch { ... }`)**: This helps the script continue even if it encounters a problem with a specific image.

This script is self-contained and should work on any Windows machine with PowerShell without needing extra installations beyond what's already part of the .NET Framework. Let me know if you have any questions!

JJJ

#>