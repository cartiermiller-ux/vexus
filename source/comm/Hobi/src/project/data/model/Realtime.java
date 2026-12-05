package project.data.model;

import java.text.DecimalFormat;

import javax.persistence.Column;
import javax.persistence.Table;

import kernel.bo.EntityObject;
import kernel.util.Arith;
import kernel.util.DateUtils;

/**
 * 实时价格
 */
@Table(name="T_REALTIME")
public class Realtime extends EntityObject implements Comparable<Realtime>, Cloneable {
	/**
	 * UID
	 */
	private static final long serialVersionUID = -4957441549674121537L;
	
	/**
	 * 产品代码
	 */
	@Column(name="SYMBOL")
	private String symbol;
	
	/**
	 * 时间戳
	 */
	@Column(name="TS")
	private Long ts;
	
	/**
	 * 时间戳的"yyyy-MM-dd HH:mm:ss"格式
	 */
	private String current_time;
	
	/**
	 * 产品名称
	 */
	@Column(name="NAME")
	private String name;
	
	/**
	 * 开盘价
	 */
	@Column(name="OPEN")
	private Double open;

	/**
	 * 最新价
	 */
	@Column(name="CLOSE")
	private Double close;
	
	/**
	 * 最高价
	 */
	@Column(name="HIGH")
	private Double high;
	
	/**
	 * 最低价
	 */
	@Column(name="LOW")
	private Double low;
	
	/**
	 **
	 * 成交额 金额
	 */
	@Column(name="VOLUME")
	private Double volume;
	
	/**
	 * 成交量 币个数
	 */
	@Column(name="AMOUNT")
	private Double amount;

	/**
	 * 涨跌幅
	 */
	private double change_ratio;

	public Double getChange_ratio() {
		// 防护：行情源可能返回开盘价为0(或空)的无效数据(如已下架交易对的全零ticker)，
		// 原实现直接做 BigDecimal 除法会抛 ArithmeticException("/ by zero")，
		// 导致整批行情接口500。此处对无效行情统一按 0 涨跌幅处理。
		if (open == null || close == null || open.doubleValue() == 0D) {
			change_ratio = 0D;
			return Double.valueOf(0D);
		}
		change_ratio = Arith.div(Arith.sub(close, open), open);
		change_ratio = Arith.mul(change_ratio, 100);
		DecimalFormat df = new DecimalFormat("#.##");
		return Double.valueOf(df.format(change_ratio));
	}

	/**
	 * change_ratio,asc升序 desc 降序
	 */
	public String order;

	public String getSymbol() {
		return symbol;
	}

	public void setSymbol(String symbol) {
		this.symbol = symbol;
	}

	public Long getTs() {
		return ts;
	}

	public void setTs(Long ts) {
		this.ts = ts;
		getCurrent_time();
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public Double getOpen() {
		return open;
	}

	public void setOpen(Double open) {
		this.open = open;
	}

	public Double getHigh() {
		return high;
	}

	public void setHigh(Double high) {
		this.high = high;
	}

	public Double getLow() {
		return low;
	}

	public void setLow(Double low) {
		this.low = low;
	}

	public Double getVolume() {
		return volume;
	}

	public void setVolume(Double volume) {
		this.volume = volume;
	}

	public Double getAmount() {
		return amount;
	}

	public void setAmount(Double amount) {
		this.amount = amount;
	}

	public static long getSerialversionuid() {
		return serialVersionUID;
	}

	public String getCurrent_time() {

		current_time = DateUtils.timeStamp2Date(String.valueOf(ts));
		return current_time;
	}

	public Double getClose() {
		return close;
	}

	public void setClose(Double close) {
		this.close = close;
	}

	@Override
	public int compareTo(Realtime realtime) {
		if ("asc".equals(order)) {
			if (this.getChange_ratio() == realtime.getChange_ratio()) {
				return 0;
			} else if (this.getChange_ratio() > realtime.getChange_ratio()) {
				return 1;
			} else if (this.getChange_ratio() < realtime.getChange_ratio()) {
				return -1;
			}
			return 0;
		} else if ("desc".equals(order)) {
			if (this.getChange_ratio() == realtime.getChange_ratio()) {
				return 0;
			} else if (this.getChange_ratio() < realtime.getChange_ratio()) {
				return 1;
			} else if (this.getChange_ratio() > realtime.getChange_ratio()) {
				return -1;
			}
			return 0;
		}

		if (this.ts > realtime.getTs()) {
			return 1;
		} else if (this.ts < realtime.getTs()) {
			return -1;
		}
		return 0;

	}

	public void setOrder(String order) {
		this.order = order;
	}

	@Override
	public Object clone() throws CloneNotSupportedException {
		return super.clone();
	}

}
