class TreeModel {
  final String id;
  final String name;
  final String species;
  final String registeredDate;
  final String status;
  final String statusIcon;
  final String location;
  final int heightCm;
  final int ageDays;
  final double co2Absorbed;
  final String healthStatus;

  TreeModel({
    required this.id,
    required this.name,
    required this.species,
    required this.registeredDate,
    required this.status,
    required this.statusIcon,
    required this.location,
    required this.heightCm,
    required this.ageDays,
    required this.co2Absorbed,
    required this.healthStatus,
  });

  factory TreeModel.fromJson(Map<String, dynamic> json) {
    return TreeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      species: json['species'] ?? '',
      registeredDate: json['registeredDate'] ?? '',
      status: json['status'] ?? '',
      statusIcon: json['statusIcon'] ?? '',
      location: json['location'] ?? '',
      heightCm: json['heightCm'] ?? 0,
      ageDays: json['ageDays'] ?? 0,
      co2Absorbed: (json['co2Absorbed'] ?? 0).toDouble(),
      healthStatus: json['healthStatus'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'registeredDate': registeredDate,
      'status': status,
      'statusIcon': statusIcon,
      'location': location,
      'heightCm': heightCm,
      'ageDays': ageDays,
      'co2Absorbed': co2Absorbed,
      'healthStatus': healthStatus,
    };
  }
}

class CampaignModel {
  final String id;
  final String name;
  final String date;
  final int targetTrees;
  final int currentTrees;
  final String description;

  CampaignModel({
    required this.id,
    required this.name,
    required this.date,
    required this.targetTrees,
    required this.currentTrees,
    required this.description,
  });

  double get progress => currentTrees / targetTrees;

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      date: json['date'] ?? '',
      targetTrees: json['targetTrees'] ?? 0,
      currentTrees: json['currentTrees'] ?? 0,
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'targetTrees': targetTrees,
      'currentTrees': currentTrees,
      'description': description,
    };
  }
}

class ZoneModel {
  final String id;
  final String name;
  final String soilType;
  final String vegetation;
  final String priority;
  final String priorityLevel; // 'high', 'medium', 'low'

  ZoneModel({
    required this.id,
    required this.name,
    required this.soilType,
    required this.vegetation,
    required this.priority,
    required this.priorityLevel,
  });

  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    return ZoneModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      soilType: json['soilType'] ?? '',
      vegetation: json['vegetation'] ?? '',
      priority: json['priority'] ?? '',
      priorityLevel: json['priorityLevel'] ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'soilType': soilType,
      'vegetation': vegetation,
      'priority': priority,
      'priorityLevel': priorityLevel,
    };
  }
}

class CommunityTaskModel {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final bool isUrgent;

  CommunityTaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.isUrgent,
  });

  factory CommunityTaskModel.fromJson(Map<String, dynamic> json) {
    return CommunityTaskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      timeAgo: json['timeAgo'] ?? '',
      isUrgent: json['isUrgent'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'timeAgo': timeAgo,
      'isUrgent': isUrgent,
    };
  }
}

class LeaderboardModel {
  final String rank;
  final String name;
  final int trees;
  final bool isCurrentUser;

  LeaderboardModel({
    required this.rank,
    required this.name,
    required this.trees,
    required this.isCurrentUser,
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      rank: json['rank'] ?? '',
      name: json['name'] ?? '',
      trees: json['trees'] ?? 0,
      isCurrentUser: json['isCurrentUser'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'name': name,
      'trees': trees,
      'isCurrentUser': isCurrentUser,
    };
  }
}

class ActivityModel {
  final String id;
  final String action;
  final String timeAgo;
  final String icon;

  ActivityModel({
    required this.id,
    required this.action,
    required this.timeAgo,
    required this.icon,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] ?? '',
      action: json['action'] ?? '',
      timeAgo: json['timeAgo'] ?? '',
      icon: json['icon'] ?? '✓',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'timeAgo': timeAgo,
      'icon': icon,
    };
  }
}
