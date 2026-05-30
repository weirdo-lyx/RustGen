"""
通用数据验证工具模块：补充Pydantic模型的数据验证逻辑
核心作用：提供可复用的自定义验证函数，供Pydantic模型通过@field_validator装饰器直接调用
          减少重复验证代码，统一验证规则和错误提示，提升数据输入的合法性和一致性
当前功能：聚焦日期时间格式验证（严格遵循ISO 8601标准），确保时间类输入数据的格式规范、可解析
涉及Python特性：datetime模块原生ISO格式解析能力、异常捕获机制、自定义业务异常提示
适用场景：Pydantic模型中所有日期时间类型字段（如请求参数、数据入库前、第三方接口数据接收等场景）
"""

# 导入datetime模块：核心用于ISO 8601格式字符串的解析与合法性校验
# 依赖其fromisoformat方法（Python 3.11+完全支持ISO 8601全格式，低版本需注意兼容子集）
from datetime import datetime


def validate_datetime(value):
    """
    自定义日期时间格式验证函数：校验输入值是否符合ISO 8601标准格式，解析后返回datetime对象
    专为Pydantic模型设计：被@field_validator装饰器调用时，自动处理字段输入的格式校验

    参数说明：
        value: str - 待验证的日期时间字符串（输入来源可为HTTP请求参数、JSON数据、配置文件等）
                    合法示例："2024-05-20"（仅日期）、"2024-05-20T14:30:00"（日期+时间）、
                              "2024-05-20T14:30:00.123456"（含微秒）、"2024-05-20T14:30:00+08:00"（带时区）

    返回值：
        datetime.datetime - 解析成功后的datetime对象（保留输入中的时间精度、时区信息，无时区则为原生本地时间）
                          该返回值会被Pydantic模型接收，作为字段的最终有效值

    异常说明：
        ValueError: 当输入值不符合ISO 8601格式、无法被datetime.fromisoformat解析时触发
                    异常信息包含明确的格式示例，便于调用方（如前端、第三方系统）快速修正输入
                    Pydantic会自动捕获该异常，转化为标准化的验证错误响应（如422 Unprocessable Entity）
    """
    try:
        # 调用datetime.fromisoformat方法解析输入字符串：
        # 1. 原生支持ISO 8601标准的核心格式，无需手动编写正则表达式，解析效率更高、容错性更合理
        # 2. 自动保留输入中的时间精度（如微秒）和时区信息（如+08:00），避免手动处理格式丢失信息
        # 3. 若输入为非ISO格式字符串，直接触发ValueError，进入异常处理逻辑
        return datetime.fromisoformat(value)
    except ValueError:
        # 自定义异常提示：明确告知期望的格式标准和具体示例，降低用户理解成本
        # 避免模糊提示（如"格式错误"），提升问题排查效率
        raise ValueError(
            "无效的日期时间格式，请严格遵循ISO 8601标准 "
            "(支持示例：YYYY-MM-DD、YYYY-MM-DDTHH:MM:SS、YYYY-MM-DDTHH:MM:SS.ffffff、YYYY-MM-DDTHH:MM:SS+08:00)"
        )