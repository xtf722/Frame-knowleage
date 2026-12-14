# App 实作四课的源码入口

[课程路线](../besideyou-app/README.md#december) · [机器可读清单](app-december-sources.json) · [复核记录](app-december-validation.md)

2026-12-14 读取本地 App `2.7.0`，HEAD 为 `f060a529fee34c5fd024cc035d7edc7a36ad755b`，父工作区为 `07451775f4ce08db3dad22119ca2bc1d4129b82b`。两者都有既有改动。范围是上期之后的四组问题，按练习难度排列。提交用于定位演进，细节以这次读取的实现和维护文档为准。没有按提交作者认定个人贡献，也没有核对线上部署。

在有权限的 App 源码目录内按表中路径查找关键词，行号指第一次匹配，有时会先到调用处。先搜讲义指定的函数，再看同一组测试。公开材料仅记录相对路径、检索词、提交和指纹。

带 † 的三个文件取自本地工作区。与 HEAD 对比，已有差异涉及换图箭头、配套说明和测试中的照片定位。已核对其与必填校验的边界。SHA-256 按所读文件的原始字节计算，换行符变化也可能触发差异。要复现已提交的必填改动，可从 `3d41b5218` 查看。

<a id="gift"></a>
## 14　礼物必填

[回讲义](../besideyou-app/14-gift-validation.md) · `3d41b5218`（2026-12-11）

| App 相对路径 | 关键词及首次匹配行 |
| --- | --- |
| `lib/app/pages/events/README.md` † | `必填提示` L38 |
| `lib/app/pages/events/christmas_gift_activity.dart` | `_wrap()` L288、`ListenableBuilder(` L620 |
| `lib/app/pawventures/christmas_gift.dart` | `class ChristmasGiftSession` L160、`void updateName` L255、`void _clearIssue` L267、`Future<bool> confirm(` L387 |
| `lib/app/pages/events/christmas_gift_sheet.dart` † | `class _GiftForm` L869、`class _GiftField` L1056、`inlineError` L1075 |
| `test/app/pawventures/christmas_gift_session_test.dart` | `blank gift fields do not upload` L84 |
| `test/app/pages/events/christmas_gift_flow_test.dart` † | `Wrap shows missing prompts inside the inputs` L202 |

<a id="photos"></a>
## 15　建宠照片补传

[回讲义](../besideyou-app/15-photo-retry.md) · `89e4e987b`（2026-12-12）

| App 相对路径 | 关键词及首次匹配行 |
| --- | --- |
| `lib/app/pages/pet_create/README.html` | `同一建宠草稿的照片重试` L162 |
| `lib/app/pages/pet_create/memory/pet_create_memory_page.dart` | `_submitMemory()` L123 |
| `lib/app/pages/pet_create/flow/pet_create_flow_step_pages.dart` | `finalSubmission` L235、`submitPetAndContinue` L246 |
| `lib/app/pages/pet_create/flow/pet_create_flow_coordinator.dart` | `Future<void> submitPetAndContinue` L182、`submissionIsCurrent()` L238、`_openCreatedAddSpacePetSpace` L395、`Future<void> _showSubmitFailure` L862 |
| `lib/app/pages/pet_create/flow/pet_create_flow_submitter.dart` | `_prepareCreateRequest` L97、`rememberUploadedPhoto` L162、`_submitDraftToServer` L58、`clearUploadedPhotos` L240 |
| `lib/app/pages/pet_create/flow/pet_create_flow_controller.dart` | `uploadedPhotoAt` L100、`void updateFacePhotoSelection` L236、`void updateFullBodyPhotoSlots` L257、`void updateCreateContext` L285 |
| `lib/app/pages/pet_create/data/pet_create_repository.dart` | `class GatewayPetCreateRepository` L32、`uploadSourceImage` L23、`createPet(` L29 |
| `test/app/pages/pet_create/flow/pet_create_flow_submitter_test.dart` | `only retries the failed photo` L205、`add-space keeps uploads` L235、`refreshing the same draft context` L293 |
| `test/app/di/besideyou_app_scope_lifecycle_test.dart` | `rememberUploadedPhoto` L1094、`uploadedPhotoAt` L1127 |
| `test/app/pet_create_share_photo_to_pet_space_flow_test.dart` | `add-space memory submission enters created pet space` L426 |

<a id="slots"></a>
## 16　空位和旧查询

[回讲义](../besideyou-app/16-slot-receipt.md) · `35494fef2`（2026-11-25）、`a4b4b8a22`（2026-11-26）

| App 相对路径 | 关键词及首次匹配行 |
| --- | --- |
| `lib/app/pages/manage_companions/README.html` | `槽位展示` L19、`槽位动作` L20 |
| `lib/app/pets/README.md` | `V2 解锁成功的回执` L42 |
| `lib/app/pages/manage_companions/manage_companions_page.dart` | `showAvailableSlots` L230、`Future<void> _handleAddSpace` L1193、`showQuoteAgain` L1324、`Future<bool> _unlockSlot` L1483、`appliedReceipt` L1589 |
| `lib/app/pets/pet_slots_repository.dart` | `bool get hasSlotActions` L79、`transaction <= 0` L185 |
| `lib/app/pages/my_space/my_space_page_logic.dart` | `availableSlotCount` L59、`applySlotUnlockReceipt` L172 |
| `lib/app/pets/user_pet_center_load_controller.dart` | `bool applySlotUnlockReceipt` L77、`final int generation = ++_generation` L233、`if (generation == _generation)` L245 |
| `test/app/pages/manage_companions_add_slots_test.dart` | `V2 white Add can pre-buy` L275、`V2 grey asks to use` L390、`V2 total of eight` L433 |

<a id="video"></a>
## 17　视频分块与性能对照

[回讲义](../besideyou-app/17-video-stream.md) · `0ff31107d`（2026-12-13）、`372cc4fa9`（2026-12-13）、`5aeef967c`（2026-12-13）、`c1a84d7f4`（2026-12-13）、`30e6cb2dd`（2026-12-13）

| App 相对路径 | 关键词及首次匹配行 |
| --- | --- |
| `lib/app/pages/moment/README.md` | `视频票据仅留在` L110、`按选择顺序把相邻的视频` L131 |
| `lib/app/media/README.md` | `视频文件预检` L86 |
| `lib/app/api/README.md` | `每次尝试只发一个固定长度的 PUT` L577 |
| `lib/app/pages/moment/moment_edit_page.dart` | `_handleUpload()` L486、`_uploadOnce()` L497 |
| `lib/app/pages/moment/moment_media_file_resolver.dart` | `class SystemMomentMediaFileResolver` L39、`Stream<AppMediaResolveResult> _resolveInOrder` L88 |
| `lib/app/pages/moment/data/moment_repository.dart` | `_saveMedia<T>` L126、`class MomentUploadFile` L509 |
| `lib/app/media/app_video_upload_snapshot.dart` | `class AppVideoUploadFile` L73、`preflight(` L97、`yield block` L189 |
| `lib/app/api/app_api_video_upload.dart` | `Future<String> _upload` L72、`snapshot.openStream` L124 |
| `lib/app/api/app_api_direct_upload.dart` | `Future<void> putStream` L94 |
| `test/app/api/app_api_video_upload_test.dart` | `a changed second block fails` L59、`a picked video reopens a verified stream` L238、`transient PUT failure retries` L375 |
| `test/app/pages/moment_media_file_resolver_test.dart` | `preflights two adjacent videos` L17 |
| `goals/2026-12-12-besideo-ux-performance/assessment.md` | `video-file-stream` L82、`android-upload-benchmark` L100、`id="dual-video-preflight"` L123 |

## 如何使用这些证据

- 14 的会话测试和 Widget 测试分别检查副作用和实际布局。15 的三图题是推演，项目补传用例使用四张图。16 的测试让旧队列在第二次解锁后才完成。上述测试本次仅阅读。
- 17 的三文件缓冲区对照与模拟器测量分开。实现演进依次为复用字节快照、按块发送、按需打开文件、相邻视频成对预检。`c1a84d7f4` 记录的是此前两个版本的模拟器对照。读表时保留实验环境和相应的版本。
- 这些材料只解释所选路径。Dart 与 Flutter 的公开说明在各课相应位置链接，2026-12-14 核对了 `trim`、集合、`Future.wait`、`Completer`、Stream 和 `ListenableBuilder` 的语义。动态网页不作为项目锁定版本或实际运行结果的证明。

在本库根目录运行 `python tools/verify_knowledge.py --manifest evidence/app-december-sources.json --source-root /path/to/besideyou-flutter`，将最后的路径换成自己的 App 根目录。原有来源清单保持各自的读取日期。
