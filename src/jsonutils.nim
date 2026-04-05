# SPDX-License-Identifier: AGPL-3.0-only
import std/[json, options, times]

import types, query

proc toJson*(q: Query): JsonNode
proc toJson*(u: User): JsonNode
proc toJson*(info: AccountInfo): JsonNode
proc toJson*(bc: Broadcast): JsonNode
proc toJson*(variant: VideoVariant): JsonNode
proc toJson*(video: Video): JsonNode
proc toJson*(gif: Gif): JsonNode
proc toJson*(photo: Photo): JsonNode
proc toJson*(media: Media): JsonNode
proc toJson*(photo: GalleryPhoto): JsonNode
proc toJson*(poll: Poll): JsonNode
proc toJson*(card: Card): JsonNode
proc toJson*(stats: TweetStats): JsonNode
proc toJson*(tweet: Tweet; depth=1): JsonNode
proc toJson*(tweets: Tweets): JsonNode
proc toJson*(thread: Chain): JsonNode
proc toJson*(replies: Result[Chain]): JsonNode
proc toJson*(timeline: Timeline): JsonNode
proc toJson*(users: Result[User]): JsonNode
proc toJson*(profile: Profile): JsonNode
proc toJson*(conv: Conversation): JsonNode
proc toJson*(edits: EditHistory): JsonNode
proc toJson*(list: List): JsonNode

proc jsonTime(dt: DateTime): JsonNode =
  if dt.year > 1:
    %(dt.utc.format("yyyy-MM-dd'T'HH:mm:ss'Z'"))
  else:
    newJNull()

proc toJson*(q: Query): JsonNode =
  %*{
    "kind": $q.kind,
    "view": q.view,
    "text": q.text,
    "filters": q.filters,
    "includes": q.includes,
    "excludes": q.excludes,
    "fromUser": q.fromUser,
    "since": q.since,
    "until": q.until,
    "minLikes": q.minLikes,
    "sep": q.sep,
    "rawQuery": genQueryParam(q)
  }

proc toJson*(u: User): JsonNode =
  %*{
    "id": u.id,
    "username": u.username,
    "fullname": u.fullname,
    "location": u.location,
    "website": u.website,
    "bio": u.bio,
    "userPic": u.userPic,
    "banner": u.banner,
    "pinnedTweet": $u.pinnedTweet,
    "following": u.following,
    "followers": u.followers,
    "tweets": u.tweets,
    "likes": u.likes,
    "media": u.media,
    "verifiedType": $u.verifiedType,
    "protected": u.protected,
    "suspended": u.suspended,
    "joinDate": jsonTime(u.joinDate)
  }

proc toJson*(info: AccountInfo): JsonNode =
  %*{
    "username": info.username,
    "fullname": info.fullname,
    "userPic": info.userPic,
    "joinDate": jsonTime(info.joinDate),
    "verifiedType": $info.verifiedType,
    "suspended": info.suspended,
    "basedIn": info.basedIn,
    "source": info.source,
    "usernameChanges": info.usernameChanges,
    "lastUsernameChange": jsonTime(info.lastUsernameChange),
    "affiliateUsername": info.affiliateUsername,
    "affiliateLabel": info.affiliateLabel,
    "isIdentityVerified": info.isIdentityVerified,
    "verifiedSince": jsonTime(info.verifiedSince),
    "overrideVerifiedYear": info.overrideVerifiedYear
  }

proc toJson*(bc: Broadcast): JsonNode =
  %*{
    "id": bc.id,
    "title": bc.title,
    "state": bc.state,
    "thumb": bc.thumb,
    "mediaKey": bc.mediaKey,
    "m3u8Url": bc.m3u8Url,
    "totalWatched": bc.totalWatched,
    "startTime": jsonTime(bc.startTime),
    "endTime": jsonTime(bc.endTime),
    "replayStart": bc.replayStart,
    "availableForReplay": bc.availableForReplay,
    "user": bc.user.toJson()
  }

proc toJson*(variant: VideoVariant): JsonNode =
  %*{
    "contentType": $variant.contentType,
    "url": variant.url,
    "bitrate": variant.bitrate,
    "resolution": variant.resolution
  }

proc toJson*(video: Video): JsonNode =
  let variants = newJArray()
  for variant in video.variants:
    variants.add variant.toJson()

  result = %*{
    "durationMs": video.durationMs,
    "url": video.url,
    "thumb": video.thumb,
    "available": video.available,
    "reason": video.reason,
    "title": video.title,
    "description": video.description,
    "playbackType": $video.playbackType
  }
  result["variants"] = variants

proc toJson*(gif: Gif): JsonNode =
  %*{
    "url": gif.url,
    "thumb": gif.thumb,
    "altText": gif.altText
  }

proc toJson*(photo: Photo): JsonNode =
  %*{
    "url": photo.url,
    "altText": photo.altText
  }

proc toJson*(media: Media): JsonNode =
  result = %*{
    "kind": $media.kind
  }
  case media.kind
  of photoMedia:
    result["photo"] = media.photo.toJson()
  of videoMedia:
    result["video"] = media.video.toJson()
  of gifMedia:
    result["gif"] = media.gif.toJson()

proc toJson*(photo: GalleryPhoto): JsonNode =
  %*{
    "url": photo.url,
    "tweetId": photo.tweetId,
    "color": photo.color
  }

proc toJson*(poll: Poll): JsonNode =
  %*{
    "options": poll.options,
    "values": poll.values,
    "votes": poll.votes,
    "leader": poll.leader,
    "status": poll.status
  }

proc toJson*(card: Card): JsonNode =
  result = %*{
    "kind": $card.kind,
    "url": card.url,
    "title": card.title,
    "dest": card.dest,
    "text": card.text,
    "image": card.image
  }
  result["video"] =
    if card.video.isSome: card.video.get().toJson()
    else: newJNull()

proc toJson*(stats: TweetStats): JsonNode =
  %*{
    "replies": stats.replies,
    "retweets": stats.retweets,
    "likes": stats.likes,
    "views": stats.views
  }

proc toJson*(tweet: Tweet; depth=1): JsonNode =
  if tweet.isNil:
    return newJNull()

  let
    replies = newJArray()
    mediaTags = newJArray()
    media = newJArray()
    history = newJArray()

  for username in tweet.reply:
    replies.add %username
  for user in tweet.mediaTags:
    mediaTags.add user.toJson()
  for item in tweet.media:
    media.add item.toJson()
  for item in tweet.history:
    history.add %($item)

  result = %*{
    "id": $tweet.id,
    "threadId": $tweet.threadId,
    "replyId": $tweet.replyId,
    "user": tweet.user.toJson(),
    "text": tweet.text,
    "time": jsonTime(tweet.time),
    "pinned": tweet.pinned,
    "hasThread": tweet.hasThread,
    "available": tweet.available,
    "tombstone": tweet.tombstone,
    "location": tweet.location,
    "source": tweet.source,
    "stats": tweet.stats.toJson(),
    "note": tweet.note,
    "isAd": tweet.isAd,
    "isAI": tweet.isAI
  }
  result["reply"] = replies
  result["mediaTags"] = mediaTags
  result["media"] = media
  result["history"] = history
  result["attribution"] =
    if tweet.attribution.isSome: tweet.attribution.get().toJson()
    else: newJNull()
  result["card"] =
    if tweet.card.isSome: tweet.card.get().toJson()
    else: newJNull()
  result["poll"] =
    if tweet.poll.isSome: tweet.poll.get().toJson()
    else: newJNull()
  if depth > 0:
    result["retweet"] =
      if tweet.retweet.isSome: tweet.retweet.get().toJson(depth - 1)
      else: newJNull()
    result["quote"] =
      if tweet.quote.isSome: tweet.quote.get().toJson(depth - 1)
      else: newJNull()
  else:
    result["retweet"] = newJNull()
    result["quote"] = newJNull()

proc toJson*(tweets: Tweets): JsonNode =
  result = newJArray()
  for tweet in tweets:
    result.add tweet.toJson()

proc toJson*(thread: Chain): JsonNode =
  %*{
    "content": thread.content.toJson(),
    "hasMore": thread.hasMore,
    "cursor": thread.cursor
  }

proc toJson*(replies: Result[Chain]): JsonNode =
  let content = newJArray()
  for thread in replies.content:
    content.add thread.toJson()

  result = %*{
    "top": replies.top,
    "bottom": replies.bottom,
    "beginning": replies.beginning,
    "query": replies.query.toJson()
  }
  result["content"] = content

proc toJson*(timeline: Timeline): JsonNode =
  let content = newJArray()
  for thread in timeline.content:
    content.add thread.toJson()

  result = %*{
    "top": timeline.top,
    "bottom": timeline.bottom,
    "beginning": timeline.beginning,
    "query": timeline.query.toJson()
  }
  result["content"] = content

proc toJson*(users: Result[User]): JsonNode =
  let content = newJArray()
  for user in users.content:
    content.add user.toJson()

  result = %*{
    "top": users.top,
    "bottom": users.bottom,
    "beginning": users.beginning,
    "query": users.query.toJson()
  }
  result["content"] = content

proc toJson*(profile: Profile): JsonNode =
  let photoRail = newJArray()
  for item in profile.photoRail:
    photoRail.add item.toJson()

  result = %*{
    "user": profile.user.toJson(),
    "tweets": profile.tweets.toJson(),
    "accountInfo": profile.accountInfo.toJson()
  }
  result["photoRail"] = photoRail
  result["pinned"] =
    if profile.pinned.isSome: profile.pinned.get().toJson()
    else: newJNull()

proc toJson*(conv: Conversation): JsonNode =
  if conv.isNil:
    return newJNull()

  %*{
    "tweet": conv.tweet.toJson(),
    "before": conv.before.toJson(),
    "after": conv.after.toJson(),
    "replies": conv.replies.toJson()
  }

proc toJson*(edits: EditHistory): JsonNode =
  let history = newJArray()
  for tweet in edits.history:
    history.add tweet.toJson()

  result = %*{
    "latest": edits.latest.toJson()
  }
  result["history"] = history

proc toJson*(list: List): JsonNode =
  %*{
    "id": list.id,
    "name": list.name,
    "userId": list.userId,
    "username": list.username,
    "description": list.description,
    "members": list.members,
    "banner": list.banner
  }
