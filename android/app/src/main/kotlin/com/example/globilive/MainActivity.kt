package com.example.globilive

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "video_merger_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "mergeVideoAndAudio" -> {
                    val videoPath = call.argument<String>("videoPath")
                    val audioPath = call.argument<String>("audioPath")
                    val outputPath = call.argument<String>("outputPath")

                    if (videoPath == null || audioPath == null || outputPath == null) {
                        result.error("INVALID_ARGS", "Missing required paths", null)
                        return@setMethodCallHandler
                    }

                    val merged = mergeVideoAndAudio(videoPath, audioPath, outputPath)
                    if (merged != null) {
                        result.success(merged)
                    } else {
                        result.error("MERGE_FAILED", "Failed to merge audio + video", null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun mergeVideoAndAudio(
        videoPath: String,
        audioPath: String,
        outputPath: String
    ): String? {
        return try {
            val videoExtractor = MediaExtractor()
            videoExtractor.setDataSource(videoPath)

            val audioExtractor = MediaExtractor()
            audioExtractor.setDataSource(audioPath)

            var videoTrackIndex = -1
            var audioTrackIndex = -1

            // Find video track
            for (i in 0 until videoExtractor.trackCount) {
                val format = videoExtractor.getTrackFormat(i)
                if (format.getString(MediaFormat.KEY_MIME)?.startsWith("video/") == true) {
                    videoTrackIndex = i
                    break
                }
            }

            // Find audio track
            for (i in 0 until audioExtractor.trackCount) {
                val format = audioExtractor.getTrackFormat(i)
                if (format.getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true) {
                    audioTrackIndex = i
                    break
                }
            }

            if (videoTrackIndex == -1 || audioTrackIndex == -1) return null

            videoExtractor.selectTrack(videoTrackIndex)
            audioExtractor.selectTrack(audioTrackIndex)

            val muxer = MediaMuxer(outputPath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)

            val videoFormat = videoExtractor.getTrackFormat(videoTrackIndex)
            val muxerVideoTrack = muxer.addTrack(videoFormat)

            val audioFormat = audioExtractor.getTrackFormat(audioTrackIndex)
            val muxerAudioTrack = muxer.addTrack(audioFormat)

            muxer.start()

            val buffer = ByteArray(1 * 1024 * 1024) // 1MB buffer
            val byteBuffer = java.nio.ByteBuffer.wrap(buffer)
            val info = MediaCodec.BufferInfo()

            // Write video data
            while (true) {
                info.offset = 0
                val sampleSize = videoExtractor.readSampleData(byteBuffer, 0)
                if (sampleSize < 0) break

                info.size = sampleSize
                info.presentationTimeUs = videoExtractor.sampleTime
                info.flags = videoExtractor.sampleFlags

                muxer.writeSampleData(muxerVideoTrack, byteBuffer, info)
                videoExtractor.advance()
            }

            // Write audio data
            while (true) {
                info.offset = 0
                val sampleSize = audioExtractor.readSampleData(byteBuffer, 0)
                if (sampleSize < 0) break

                info.size = sampleSize
                info.presentationTimeUs = audioExtractor.sampleTime
                info.flags = audioExtractor.sampleFlags

                muxer.writeSampleData(muxerAudioTrack, byteBuffer, info)
                audioExtractor.advance()
            }

            muxer.stop()
            muxer.release()
            videoExtractor.release()
            audioExtractor.release()

            outputPath

        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }
}
